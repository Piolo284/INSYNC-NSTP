const Attendance = require('../models/Attendance');
const { notifyUser } = require('./notify');
const { recalculateGrade } = require('./gradeCalculator');

/** Rows a trainee may see / that count toward grades and the absence limit.
 * Rows from before the finalize step existed have no `finalized` value and
 * count as final. */
const FINAL = { finalized: { $ne: false } };

/**
 * The officer's "finalize the day": turns each pending time-in/time-out row
 * in `scope` into the day's single final attendance and releases it to the
 * trainee.
 *
 *   time in ✓ + time out ✓  → stays Present (or Late)
 *   time in ✓ + time out ✗  → Absent
 *   time in ✗ (+ anything)  → Absent (no time-in = an Absent row already,
 *                              and a time-out can't be recorded without one)
 *   QR scanned but code never verified → Absent
 *
 * Officer-set statuses (Excused, manual Absent) are left as they are.
 * Safe to run more than once: rows already final are not touched again.
 */
async function finalizeAttendance(scope, { recordedBy = null } = {}) {
  const pending = { ...scope, finalized: false };

  // Scanned but never entered the emailed code.
  const unverified = await Attendance.updateMany(
    { ...pending, verified: false },
    {
      $set: {
        status: 'Absent',
        time: '',
        verified: true,
        verificationCode: null,
        verificationExpiresAt: null,
        remarks: 'QR scan was never verified.',
        recordedBy,
      },
    }
  );

  // Timed in but never timed out.
  const noTimeOut = await Attendance.updateMany(
    { ...pending, status: { $in: ['Present', 'Late'] }, checkOutAt: null },
    {
      $set: {
        status: 'Absent',
        checkOutVerificationCode: null,
        checkOutVerificationExpiresAt: null,
        remarks: 'Timed in but did not time out.',
        recordedBy,
      },
    }
  );

  const rows = await Attendance.find(pending).select('_id studentId program title date status');
  if (!rows.length) {
    return { finalizedCount: 0, markedAbsentCount: 0 };
  }

  await Attendance.updateMany({ _id: { $in: rows.map((r) => r._id) } }, { $set: { finalized: true } });

  // Each trainee gets their final result for the day, once.
  const day = (d) =>
    new Date(d).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  await Promise.all(
    rows.map((r) =>
      notifyUser(r.studentId, {
        title: 'Attendance finalized',
        message: `Your attendance for ${r.title || 'the session'} on ${day(r.date)}: ${r.status}.`,
        type: 'attendance',
        data: { attendanceId: r._id, linkType: 'Attendance' },
      })
    )
  );

  // Grades / absence limit only count final rows, so recalculate now.
  const trainees = new Map(rows.map((r) => [String(r.studentId), r]));
  for (const r of trainees.values()) {
    await recalculateGrade(r.studentId, r.program);
  }

  return {
    finalizedCount: rows.length,
    markedAbsentCount: (unverified.modifiedCount || 0) + (noTimeOut.modifiedCount || 0),
  };
}

module.exports = { FINAL, finalizeAttendance };
