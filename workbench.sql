-- Measure a syndication tree
-- Run each statement separately in a fresh development database.

CREATE TABLE unishop.feeds (id TEXT PRIMARY KEY, parent TEXT);

INSERT INTO unishop.feeds VALUES ('Host', NULL), ('Local', 'Host'), ('Global', 'Host'), ('Campus', 'Local'), ('Arts', 'Local');

SELECT COUNT(*) AS direct
FROM unishop.feeds
WHERE parent = 'Host';

SELECT a.id, b.id
FROM unishop.feeds a
JOIN unishop.feeds b ON a.parent = b.id
WHERE b.parent = 'Host'
ORDER BY a.id;
