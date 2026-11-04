const router = require('express').Router();
const ctrl = require('../controllers/passwordResetController');
const { protect, authorize } = require('../middleware/auth');

router.use(protect);
// The forgot-password log is visible to system_maintenance_admin only —
// see the systemAdminScope.js gate. Codes are emailed automatically, so
// there's nothing to approve here.
router.use(authorize('system_maintenance_admin'));

router.get('/', ctrl.list);

module.exports = router;
