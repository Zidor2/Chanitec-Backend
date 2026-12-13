const ceeFeedbackService = require('../services/ceeFeedbackService');
const { validateFeedbackPayload } = require('../utils/ceeFeedbackValidation');

const parseUserId = (value) => {
    const id = Number(value);
    return Number.isInteger(id) && id > 0 ? id : null;
};

const formatRow = (row) => ({
    id: row.id,
    userId: row.user_id,
    route: row.route,
    selector: typeof row.selector_json === 'string'
        ? JSON.parse(row.selector_json)
        : row.selector_json,
    comment: row.comment,
    status: Boolean(row.status),
    createdAt: row.created_at
});

const createFeedback = async (req, res) => {
    const validation = validateFeedbackPayload(req.body);
    if (!validation.valid) {
        return res.status(400).json({
            error: 'Invalid feedback',
            details: validation.error
        });
    }

    const userId = parseUserId(req.user?.id);
    if (!userId) {
        return res.status(401).json({ error: 'Authentication Failed' });
    }

    try {
        const row = await ceeFeedbackService.createFeedback({
            userId,
            ...validation.value
        });
        return res.status(201).json(formatRow(row));
    } catch (error) {
        console.error('Error creating CEE feedback:', error);
        return res.status(500).json({ error: 'Unable to save feedback' });
    }
};

const listOwnFeedback = async (req, res) => {
    const userId = parseUserId(req.user?.id);
    if (!userId) {
        return res.status(401).json({ error: 'Authentication Failed' });
    }

    const route = typeof req.query.route === 'string' ? req.query.route.trim() : null;
    if (route && (!route.startsWith('/') || route.length > 500)) {
        return res.status(400).json({ error: 'Invalid feedback route' });
    }

    try {
        const rows = await ceeFeedbackService.getFeedbackForUser(
            userId,
            req.query.limit,
            route
        );
        return res.json(rows.map(formatRow));
    } catch (error) {
        console.error('Error listing CEE feedback:', error);
        return res.status(500).json({ error: 'Unable to load feedback' });
    }
};

const updateFeedbackStatus = async (req, res) => {
    const userId = parseUserId(req.user?.id);
    const feedbackId = Number(req.params.id);
    if (!userId) {
        return res.status(401).json({ error: 'Authentication Failed' });
    }
    if (!Number.isInteger(feedbackId) || feedbackId <= 0) {
        return res.status(400).json({ error: 'Invalid feedback id' });
    }
    if (typeof req.body?.status !== 'boolean') {
        return res.status(400).json({
            error: 'Invalid feedback status',
            details: 'status must be a boolean'
        });
    }

    try {
        const row = await ceeFeedbackService.updateFeedbackStatus(
            feedbackId,
            userId,
            req.body.status
        );
        if (!row) {
            return res.status(404).json({ error: 'Feedback not found' });
        }
        return res.json(formatRow(row));
    } catch (error) {
        console.error('Error updating CEE feedback status:', error);
        return res.status(500).json({ error: 'Unable to update feedback' });
    }
};

module.exports = {
    createFeedback,
    listOwnFeedback,
    updateFeedbackStatus,
    parseUserId
};
