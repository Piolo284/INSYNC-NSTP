const mongoose = require('mongoose');
const { PASSWORD_RESET_STATUSES } = require('../config/constants');

/**
 * A trainee's request to reset a forgotten password. Filing one immediately
 * emails a one-time 6-digit code to the account's registered address (see
 * controllers/passwordResetController.js), so only someone with access to
 * that inbox can finish the reset. The records double as a log that
 * system_maintenance_admin can browse under "Password Reset Requests".
 */
const passwordResetRequestSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    email: { type: String, required: true, trim: true, lowercase: true },
    reason: { type: String, trim: true, default: '' },
    status: { type: String, enum: PASSWORD_RESET_STATUSES, default: 'Code Sent', index: true },
    resetCode: { type: String, select: false, default: null },
    resetCodeAttempts: { type: Number, default: 0, select: false },
    resetCodeExpiresAt: { type: Date, default: null },
    resetCodeUsedAt: { type: Date, default: null },
    // Log details for the admin page: wrong codes entered, and why a
    // request ended without a password change (code expired, too many
    // wrong codes, replaced by a newer request…).
    failedAttempts: { type: Number, default: 0 },
    failureReason: { type: String, default: '' },
    reviewedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
    reviewNote: { type: String, default: '' },
    reviewedAt: { type: Date, default: null },
  },
  { timestamps: true }
);

// One PENDING request per trainee at a time — they can file again after a
// Rejected decision, but can't stack multiple pending requests.
passwordResetRequestSchema.index(
  { userId: 1, status: 1 },
  { unique: true, partialFilterExpression: { status: 'Pending' } }
);

module.exports = mongoose.model('PasswordResetRequest', passwordResetRequestSchema);
