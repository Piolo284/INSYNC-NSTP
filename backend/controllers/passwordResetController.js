const User = require('../models/User');
const PasswordResetRequest = require('../models/PasswordResetRequest');
const ApiError = require('../utils/ApiError');
const asyncHandler = require('../utils/asyncHandler');
const { requireFields, assertEnum } = require('../utils/validate');
const { assertStrongPassword } = require('../utils/passwordStrength');
const { sendPasswordResetCode } = require('../utils/mailer');
const { PASSWORD_RESET_STATUSES, PASSWORD_RESET_CODE_TTL_MINUTES } = require('../config/constants');
const { sixDigit, codeSentMessage, checkCode } = require('../utils/verificationCode');
const { logAccountActivity } = require('../utils/accountActivity');

/** Minimum wait between two reset emails to the same account, so the
 * endpoint can't be used to flood someone's inbox. */
const RESEND_COOLDOWN_SECONDS = 60;

function findUserByIdentifier(identifier) {
  const raw = String(identifier).trim();
  const query = raw.includes('@')
    ? { email: raw.toLowerCase() }
    : { studentId: new RegExp(`^${raw.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}$`, 'i') };
  return User.findOne(query);
}

/**
 * POST /api/auth/forgot-password
 * A locked-out trainee submits their email/Student ID (reason optional). A
 * one-time reset code is generated and emailed to the account's registered
 * address straight away — no admin approval step. The request is kept as a
 * record that system_maintenance_admin can browse (see list() below).
 */
exports.request = asyncHandler(async (req, res) => {
  requireFields(req.body, ['identifier']);

  const user = await findUserByIdentifier(req.body.identifier);
  if (!user) throw ApiError.notFound('No account found with that email or Student/Cadet ID.');

  const latest = await PasswordResetRequest.findOne({ userId: user._id }).sort({ createdAt: -1 });
  if (latest && Date.now() - latest.createdAt.getTime() < RESEND_COOLDOWN_SECONDS * 1000) {
    throw new ApiError(429, `A reset code was just sent. Please wait ${RESEND_COOLDOWN_SECONDS} seconds before requesting another.`);
  }

  const code = sixDigit();
  const request = await PasswordResetRequest.create({
    userId: user._id,
    email: user.email,
    reason: String(req.body.reason || '').trim(),
    status: 'Code Sent',
    resetCode: code,
    resetCodeExpiresAt: new Date(Date.now() + PASSWORD_RESET_CODE_TTL_MINUTES * 60000),
  });

  let mail;
  try {
    mail = await sendPasswordResetCode({
      to: user.email,
      name: user.name,
      code,
      minutes: PASSWORD_RESET_CODE_TTL_MINUTES,
    });
    codeSentMessage(mail); // throws in production when SMTP isn't configured
  } catch (err) {
    // The code never reached the trainee — don't leave a usable record (or
    // trip the resend cooldown) for a request that went nowhere.
    await PasswordResetRequest.deleteOne({ _id: request._id });
    throw err;
  }

  // Only the newest code works: retire any earlier unused ones.
  await PasswordResetRequest.updateMany(
    { userId: user._id, _id: { $ne: request._id }, status: { $in: ['Code Sent', 'Approved', 'Pending'] } },
    {
      $set: {
        status: 'Expired',
        resetCode: null,
        resetCodeExpiresAt: null,
        failureReason: 'Replaced by a newer request',
      },
    }
  );

  res.status(201).json({
    success: true,
    message: `${codeSentMessage(mail, 'your registered email')} It expires in ${PASSWORD_RESET_CODE_TTL_MINUTES} minutes.`,
    data: { id: request._id, status: request.status },
  });
});

/**
 * Brings stored statuses up to date before listing:
 *  • "Code Sent" whose code ran out → Expired ("Code expired — not used").
 *  • Records from the old admin-approval flow (Pending / Approved /
 *    Rejected) → Completed if the code was used, otherwise Expired. There
 *    is no approval step any more, so those states shouldn't show up.
 */
async function normalizeStatuses() {
  const now = new Date();
  await Promise.all([
    PasswordResetRequest.updateMany(
      { status: 'Code Sent', resetCodeExpiresAt: { $lt: now } },
      { $set: { status: 'Expired', resetCode: null, failureReason: 'Code expired — not used' } }
    ),
    PasswordResetRequest.updateMany(
      { status: { $in: ['Pending', 'Approved', 'Rejected'] }, resetCodeUsedAt: { $ne: null } },
      { $set: { status: 'Completed' } }
    ),
    PasswordResetRequest.updateMany(
      { status: { $in: ['Pending', 'Approved', 'Rejected'] }, resetCodeUsedAt: null },
      { $set: { status: 'Expired', resetCode: null, failureReason: 'Code not used' } }
    ),
  ]);
}

/**
 * GET /api/password-reset-requests — read-only log of forgot-password
 * requests for system_maintenance_admin: who asked, and whether the
 * password was actually changed.
 */
exports.list = asyncHandler(async (req, res) => {
  await normalizeStatuses();

  const filter = {};
  if (req.query.status) {
    assertEnum(req.query.status, PASSWORD_RESET_STATUSES, 'status');
    filter.status = req.query.status;
  }

  const requests = await PasswordResetRequest.find(filter)
    .populate('userId', 'name email studentId role program')
    .select('-reviewedBy -reviewNote -reviewedAt')
    .sort({ createdAt: -1 });

  res.json({ success: true, count: requests.length, data: requests });
});

/**
 * POST /api/auth/reset-password
 * Final step: the trainee submits the emailed code plus a new password.
 */
exports.reset = asyncHandler(async (req, res) => {
  requireFields(req.body, ['identifier', 'resetCode', 'newPassword']);

  const user = await findUserByIdentifier(req.body.identifier);
  if (!user) throw ApiError.badRequest('Invalid request.');

  assertStrongPassword(req.body.newPassword, [user.name, user.email, user.studentId]);

  const request = await PasswordResetRequest.findOne({
    userId: user._id,
    status: { $in: ['Code Sent', 'Approved'] },
    resetCodeUsedAt: null,
  })
    .select('+resetCode +resetCodeAttempts')
    .sort({ createdAt: -1 });

  if (!request || !request.resetCode) {
    throw ApiError.badRequest('No active reset code found. Please request a new one.');
  }
  try {
    await checkCode(request, {
      codeField: 'resetCode',
      expiresField: 'resetCodeExpiresAt',
      attemptsField: 'resetCodeAttempts',
      input: req.body.resetCode,
      restartHint: 'Please request a new reset code.',
    });
  } catch (err) {
    // Record the failed try for the admin log. checkCode wipes the code
    // when it has expired or after too many wrong guesses — that request
    // is finished, so mark it as not successful.
    const expired = /expired/i.test(err.message);
    if (!expired) request.failedAttempts = (request.failedAttempts || 0) + 1;
    if (!request.resetCode) {
      request.status = 'Expired';
      request.failureReason = expired ? 'Code expired — not used' : 'Too many incorrect codes';
    }
    await request.save();
    throw err;
  }

  user.password = req.body.newPassword;
  await user.save();

  request.status = 'Completed';
  request.resetCodeUsedAt = new Date();
  request.failureReason = '';
  await request.save();
  await logAccountActivity(user._id, 'password_changed', 'Password reset through Forgot Password.');

  res.json({ success: true, message: 'Password reset. You can now log in with your new password.' });
});
