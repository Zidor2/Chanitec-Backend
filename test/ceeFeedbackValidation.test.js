const assert = require('node:assert/strict');
const test = require('node:test');
const { validateFeedbackPayload } = require('../utils/ceeFeedbackValidation');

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

test('accepts and trims a unique feedback target', () => {
    const body = validBody();
    body.comment = '  Rendre ce bouton plus visible.  ';

    const result = validateFeedbackPayload(body);

    assert.equal(result.valid, true);
    assert.equal(result.value.comment, 'Rendre ce bouton plus visible.');
});

test('rejects empty and oversized comments', () => {
    assert.equal(validateFeedbackPayload({ ...validBody(), comment: ' ' }).valid, false);
    assert.equal(
        validateFeedbackPayload({ ...validBody(), comment: 'x'.repeat(1001) }).valid,
        false
    );
});

test('rejects ambiguous selectors and client-supplied author fields', () => {
    const ambiguous = validBody();
    ambiguous.selector.status = 'ambiguous';

    assert.equal(validateFeedbackPayload(ambiguous).valid, false);
    assert.equal(
        Object.prototype.hasOwnProperty.call(
            validateFeedbackPayload({ ...validBody(), userId: 999 }).value,
            'userId'
        ),
        false
    );
});

test('rejects missing route and malformed selector metadata', () => {
    assert.equal(validateFeedbackPayload({ ...validBody(), route: '' }).valid, false);
    assert.equal(validateFeedbackPayload({ ...validBody(), selector: {} }).valid, false);
});

test('rejects non-path routes, unknown strategies, and non-unique match counts', () => {
    assert.equal(validateFeedbackPayload({ ...validBody(), route: 'https://example.com' }).valid, false);
    assert.equal(
        validateFeedbackPayload({
            ...validBody(),
            selector: { ...validBody().selector, strategy: 'xpath' }
        }).valid,
        false
    );
    assert.equal(
        validateFeedbackPayload({
            ...validBody(),
            selector: { ...validBody().selector, matchCount: 2 }
        }).valid,
        false
    );
});
