const assert = require('node:assert/strict');
const test = require('node:test');
const ceeFeedbackService = require('../services/ceeFeedbackService');
const {
    createFeedback,
    listOwnFeedback,
    updateFeedbackStatus,
    parseUserId
} = require('../controllers/ceeFeedbackController');

const createResponse = () => {
    const response = {
        statusCode: 200,
        body: undefined,
        status(code) {
            this.statusCode = code;
            return this;
        },
        json(body) {
            this.body = body;
            return this;
        }
    };
    return response;
};

const validBody = () => ({
    route: '/clients',
    comment: 'Rendre ce bouton plus visible.',
    selector: {
        selector: '#save-client',
        strategy: 'existing-id',
        status: 'unique',
        matchCount: 1,
        reliability: 'high'
    }
});

test('requires a positive JWT user id', () => {
    assert.equal(parseUserId(undefined), null);
    assert.equal(parseUserId(null), null);
    assert.equal(parseUserId(0), null);
    assert.equal(parseUserId(7), 7);
});

test('create derives ownership from the authenticated user', async () => {
    const original = ceeFeedbackService.createFeedback;
    let received;
    ceeFeedbackService.createFeedback = async (value) => {
        received = value;
        return {
            id: 12,
            user_id: value.userId,
            route: value.route,
            selector_json: value.selectorJson,
            comment: value.comment,
            created_at: '2026-12-13T00:00:00.000Z'
        };
    };

    const response = createResponse();
    try {
        await createFeedback({
            user: { id: 4 },
            body: { ...validBody(), userId: 999 }
        }, response);
    } finally {
        ceeFeedbackService.createFeedback = original;
    }

    assert.equal(response.statusCode, 201);
    assert.equal(received.userId, 4);
    assert.equal(Object.prototype.hasOwnProperty.call(received, 'spoofedUserId'), false);
});

test('create rejects an invalid authenticated identity before persistence', async () => {
    const original = ceeFeedbackService.createFeedback;
    let called = false;
    ceeFeedbackService.createFeedback = async () => {
        called = true;
    };

    const response = createResponse();
    try {
        await createFeedback({ user: { id: 0 }, body: validBody() }, response);
    } finally {
        ceeFeedbackService.createFeedback = original;
    }

    assert.equal(response.statusCode, 401);
    assert.equal(called, false);
});

test('list always scopes the query to the authenticated user', async () => {
    const original = ceeFeedbackService.getFeedbackForUser;
    let received;
    ceeFeedbackService.getFeedbackForUser = async (userId, limit) => {
        received = { userId, limit };
        return [];
    };

    const response = createResponse();
    try {
        await listOwnFeedback({
            user: { id: 9 },
            query: { limit: '25' }
        }, response);
    } finally {
        ceeFeedbackService.getFeedbackForUser = original;
    }

    assert.deepEqual(received, { userId: 9, limit: '25' });
    assert.deepEqual(response.body, []);
});

test('status update is scoped to the authenticated owner', async () => {
    const original = ceeFeedbackService.updateFeedbackStatus;
    let received;
    ceeFeedbackService.updateFeedbackStatus = async (id, userId, status) => {
        received = { id, userId, status };
        return {
            id,
            user_id: userId,
            route: '/clients',
            selector_json: JSON.stringify(validBody().selector),
            comment: validBody().comment,
            status: status ? 1 : 0,
            created_at: '2026-12-13T00:00:00.000Z'
        };
    };

    const response = createResponse();
    try {
        await updateFeedbackStatus({
            user: { id: 6 },
            params: { id: '12' },
            body: { status: true, userId: 999 }
        }, response);
    } finally {
        ceeFeedbackService.updateFeedbackStatus = original;
    }

    assert.deepEqual(received, { id: 12, userId: 6, status: true });
    assert.equal(response.body.status, true);
});

test('status update rejects non-boolean values', async () => {
    const response = createResponse();
    await updateFeedbackStatus({
        user: { id: 6 },
        params: { id: '12' },
        body: { status: 'true' }
    }, response);

    assert.equal(response.statusCode, 400);
});
