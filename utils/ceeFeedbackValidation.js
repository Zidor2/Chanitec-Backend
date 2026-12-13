const MAX_COMMENT_LENGTH = 1000;
const MAX_ROUTE_LENGTH = 500;
const MAX_SELECTOR_LENGTH = 5000;
const SELECTOR_STRATEGIES = new Set([
    'existing-id',
    'aria-label',
    'named-control',
    'stable-class',
    'text-match',
    'dom-path'
]);

const isPlainObject = (value) =>
    value !== null && typeof value === 'object' && !Array.isArray(value);

const validateFeedbackPayload = (body) => {
    if (!isPlainObject(body)) {
        return { valid: false, error: 'Request body must be an object' };
    }

    const comment = typeof body.comment === 'string' ? body.comment.trim() : '';
    if (!comment) {
        return { valid: false, error: 'Comment is required' };
    }
    if (comment.length > MAX_COMMENT_LENGTH) {
        return { valid: false, error: `Comment must be at most ${MAX_COMMENT_LENGTH} characters` };
    }

    if (typeof body.route !== 'string' || !body.route.trim()) {
        return { valid: false, error: 'Route is required' };
    }
    const route = body.route.trim();
    if (route.length > MAX_ROUTE_LENGTH) {
        return { valid: false, error: `Route must be at most ${MAX_ROUTE_LENGTH} characters` };
    }
    if (!route.startsWith('/') || /[\u0000-\u001F\u007F]/.test(route)) {
        return { valid: false, error: 'Route must be a safe application path' };
    }

    if (!isPlainObject(body.selector)) {
        return { valid: false, error: 'Selector metadata is required' };
    }
    if (typeof body.selector.selector !== 'string' || !body.selector.selector.trim()) {
        return { valid: false, error: 'Selector value is required' };
    }
    if (body.selector.selector.length > 2000) {
        return { valid: false, error: 'Selector value must be at most 2000 characters' };
    }
    if (!SELECTOR_STRATEGIES.has(body.selector.strategy)) {
        return { valid: false, error: 'Selector strategy is invalid' };
    }
    if (body.selector.matchCount !== 1) {
        return { valid: false, error: 'Feedback must reference exactly one element' };
    }

    let selectorJson;
    try {
        selectorJson = JSON.stringify(body.selector);
    } catch {
        return { valid: false, error: 'Selector metadata must be serializable' };
    }
    if (selectorJson.length > MAX_SELECTOR_LENGTH) {
        return { valid: false, error: `Selector metadata must be at most ${MAX_SELECTOR_LENGTH} characters` };
    }

    const allowedMatchStatus = ['unique', 'ambiguous', 'missing', 'invalid'];
    if (body.selector.status && !allowedMatchStatus.includes(body.selector.status)) {
        return { valid: false, error: 'Selector status is invalid' };
    }
    if (body.selector.status !== 'unique') {
        return { valid: false, error: 'Feedback must reference a currently unique selector' };
    }

    return {
        valid: true,
        value: {
            comment,
            route,
            selectorJson
        }
    };
};

module.exports = {
    MAX_COMMENT_LENGTH,
    MAX_ROUTE_LENGTH,
    MAX_SELECTOR_LENGTH,
    SELECTOR_STRATEGIES,
    validateFeedbackPayload
};
