const DocumentModel = require('../models/Document');
const Student = require('../models/Student');
const Cadet = require('../models/Cadet');
const { COMPLETION_EXEMPT_REQUIREMENTS } = require('../config/constants');
const { notifyUser } = require('./notify');
const { recalculateGrade } = require('./gradeCalculator');

/**
 * SK Chairperson completion policy (see COMPLETION_EXEMPT_REQUIREMENTS
 * in config/constants.js). The trainee's `exemptionStatus` is derived from
 * their requirement documents:
 *   - every required document Approved   → Approved (NSTP completed)
 *   - any required document Rejected     → Rejected (must resubmit)
 *   - otherwise (missing / under review) → Pending
 * Only the trainee's own program admin may approve/reject those documents
 * (enforced in documentController.review).
 */

/** Required document titles for a special category ([] if not exempt). */
function requiredTitlesFor(category) {
  return COMPLETION_EXEMPT_REQUIREMENTS[category] || [];
}

/** The trainee's Student/Cadet profile and its program, or null. */
async function traineeProfile(userId) {
  const student = await Student.findOne({ userId });
  if (student) return { profile: student, program: 'CWTS' };
  const cadet = await Cadet.findOne({ userId });
  if (cadet) return { profile: cadet, program: 'ROTC' };
  return null;
}

function statusFromDocs(titles, docs) {
  const byTitle = new Map(docs.map((d) => [d.title, d]));
  const statuses = titles.map((t) => byTitle.get(t)?.status || 'Missing');
  if (statuses.every((s) => s === 'Approved')) return 'Approved';
  if (statuses.some((s) => s === 'Rejected')) return 'Rejected';
  return 'Pending';
}

/**
 * Recomputes and saves the trainee's exemptionStatus from their documents.
 * When it changes to/from Approved the grade is recalculated (which marks
 * them Passed with complete attendance), and the trainee is notified of the
 * admin's decision. Returns the new status.
 */
async function syncExemption(userId) {
  const found = await traineeProfile(userId);
  if (!found) return 'None';
  const { profile, program } = found;

  const titles = requiredTitlesFor(profile.specialCategory);
  const next = titles.length
    ? statusFromDocs(titles, await DocumentModel.find({ ownerId: userId, title: { $in: titles } }))
    : 'None';
  const previous = profile.exemptionStatus || 'None';
  if (next === previous) return next;

  profile.exemptionStatus = next;
  await profile.save();

  if (next === 'Approved' || previous === 'Approved') {
    await recalculateGrade(userId, program);
  }

  if (next === 'Approved') {
    await notifyUser(userId, {
      title: 'NSTP completed',
      message: `Your ${profile.specialCategory} requirements were verified by the ${program} Admin. You have completed the NSTP program and your attendance is marked complete.`,
      type: 'system',
      data: { exemptionStatus: next },
    });
  } else if (next === 'Rejected') {
    await notifyUser(userId, {
      title: 'Requirements rejected',
      message: `Your ${profile.specialCategory} requirements were not accepted by the ${program} Admin. Please upload a valid document again in My Documents.`,
      type: 'system',
      data: { exemptionStatus: next },
    });
  }
  return next;
}

/**
 * True when this document is one of the owner's SK Chairperson
 * completion requirements. Returns the owner's program too, so the caller
 * can check that the reviewer is that program's admin.
 */
async function exemptionRequirementInfo(doc) {
  const found = await traineeProfile(doc.ownerId);
  if (!found) return { isRequirement: false };
  const isRequirement = requiredTitlesFor(found.profile.specialCategory).includes(doc.title);
  return { isRequirement, program: found.program, category: found.profile.specialCategory };
}

/** userIds in `program` whose completion was already approved — they are
 * no longer expected at attendance sessions. */
async function approvedExemptUserIds(program) {
  const ProfileModel = program === 'ROTC' ? Cadet : Student;
  const rows = await ProfileModel.find({ exemptionStatus: 'Approved' }).select('userId');
  return rows.map((r) => r.userId);
}

/** Admin-facing exemption badge info for a list of trainee userIds. */
async function exemptionByUserId(userIds) {
  const [students, cadets] = await Promise.all([
    Student.find({ userId: { $in: userIds } }).select('userId specialCategory exemptionStatus'),
    Cadet.find({ userId: { $in: userIds } }).select('userId specialCategory exemptionStatus'),
  ]);
  return new Map(
    [...students, ...cadets].map((p) => [
      String(p.userId),
      { specialCategory: p.specialCategory, exemptionStatus: p.exemptionStatus || 'None' },
    ])
  );
}

module.exports = {
  requiredTitlesFor,
  syncExemption,
  exemptionRequirementInfo,
  approvedExemptUserIds,
  exemptionByUserId,
};
