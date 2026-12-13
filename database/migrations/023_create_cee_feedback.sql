-- CEE feedback is separate from Siteping feedback and uses Chanitec's users table.
CREATE TABLE IF NOT EXISTS cee_feedback (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    route VARCHAR(500) NOT NULL,
    selector_json JSON NOT NULL,
    comment TEXT NOT NULL,
    status TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cee_feedback_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    INDEX idx_cee_feedback_user_created (user_id, created_at),
    INDEX idx_cee_feedback_route (route),
    INDEX idx_cee_feedback_route_status (route, status)
);
