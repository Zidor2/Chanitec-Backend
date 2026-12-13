const { safeQuery } = require('../utils/databaseUtils');

const createFeedback = async ({ userId, route, selectorJson, comment }) => {
    const result = await safeQuery(
        `INSERT INTO cee_feedback (user_id, route, selector_json, comment)
         VALUES (?, ?, ?, ?)`,
        [userId, route, selectorJson, comment]
    );

    const rows = await safeQuery(
        `SELECT id, user_id, route, selector_json, comment, status, created_at
         FROM cee_feedback
         WHERE id = ?`,
        [result.insertId]
    );

    return rows[0];
};

const getFeedbackForUser = async (userId, limit = 50, route = null) => safeQuery(
    `SELECT id, user_id, route, selector_json, comment, status, created_at
     FROM cee_feedback
     WHERE user_id = ? AND (? IS NULL OR route = ?)
     ORDER BY created_at DESC, id DESC
     LIMIT ?`,
    [userId, route, route, Math.min(Math.max(Number(limit) || 50, 1), 100)]
);

const updateFeedbackStatus = async (id, userId, status) => {
    const result = await safeQuery(
        `UPDATE cee_feedback
         SET status = ?
         WHERE id = ? AND user_id = ?`,
        [status ? 1 : 0, id, userId]
    );

    if (!result.affectedRows) {
        return null;
    }

    const rows = await safeQuery(
        `SELECT id, user_id, route, selector_json, comment, status, created_at
         FROM cee_feedback
         WHERE id = ? AND user_id = ?`,
        [id, userId]
    );
    return rows[0] || null;
};

module.exports = {
    createFeedback,
    getFeedbackForUser,
    updateFeedbackStatus
};
