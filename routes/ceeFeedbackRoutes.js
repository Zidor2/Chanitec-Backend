const express = require('express');
const { authenticate } = require('../middleware/auth');
const ceeFeedbackController = require('../controllers/ceeFeedbackController');

const router = express.Router();

router.use(authenticate);
router.post('/', ceeFeedbackController.createFeedback);
router.get('/', ceeFeedbackController.listOwnFeedback);
router.patch('/:id/status', ceeFeedbackController.updateFeedbackStatus);

module.exports = router;
