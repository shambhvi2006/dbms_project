const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

let pool = null;

/**
 * Create a mysql2/promise connection pool for the test database.
 */
function createTestPool() {
  if (pool) return pool;

  pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_TEST_NAME || 'community_health_test',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    multipleStatements: true,
  });

  return pool;
}

/**
 * Parse a SQL file that may contain DELIMITER statements.
 * Splits the file into executable blocks, stripping DELIMITER markers
 * which are MySQL client commands not supported by mysql2.
 *
 * Returns an array of SQL strings to execute sequentially.
 */
function parseSqlWithDelimiters(sqlContent) {
  const blocks = [];
  let currentDelimiter = ';';
  let currentBlock = '';

  const lines = sqlContent.split('\n');

  for (const line of lines) {
    const trimmed = line.trim();

    // Check for DELIMITER change
    const delimiterMatch = trimmed.match(/^DELIMITER\s+(.+)$/i);
    if (delimiterMatch) {
      // Flush any pending SQL before changing delimiter
      const pending = currentBlock.trim();
      if (pending) {
        blocks.push(pending);
        currentBlock = '';
      }
      currentDelimiter = delimiterMatch[1].trim();
      continue;
    }

    // If using a custom delimiter (e.g. //), check if line ends with it
    if (currentDelimiter !== ';') {
      if (trimmed === currentDelimiter) {
        // End of a block (trigger/procedure definition)
        const pending = currentBlock.trim();
        if (pending) {
          blocks.push(pending);
        }
        currentBlock = '';
        continue;
      }
      currentBlock += line + '\n';
    } else {
      // Standard semicolon delimiter — accumulate and split on ;
      currentBlock += line + '\n';
    }
  }

  // Flush remaining content
  const remaining = currentBlock.trim();
  if (remaining) {
    blocks.push(remaining);
  }

  // For blocks that used the standard semicolon delimiter,
  // split them into individual statements
  const statements = [];
  for (const block of blocks) {
    // If the block contains multiple semicolon-terminated statements
    // (i.e., it was accumulated under the default delimiter),
    // split it into individual statements.
    // Blocks from custom delimiters (triggers/procedures) are kept whole.
    if (block.includes('CREATE TRIGGER') || block.includes('CREATE PROCEDURE')) {
      // This is a single compound statement — keep it whole
      statements.push(block);
    } else {
      // Split on semicolons, filtering out empty statements
      const parts = block.split(';')
        .map(s => s.trim())
        .filter(s => s.length > 0 && !s.match(/^--.*$/));
      for (const part of parts) {
        statements.push(part);
      }
    }
  }

  return statements;
}

/**
 * Load and execute the schema.sql file against the test database.
 * Handles DELIMITER statements by parsing and executing blocks separately.
 */
async function loadSchema() {
  const p = createTestPool();
  const schemaPath = path.resolve(__dirname, '..', '..', 'sql', 'schema.sql');
  const sqlContent = fs.readFileSync(schemaPath, 'utf8');

  const statements = parseSqlWithDelimiters(sqlContent);

  const conn = await p.getConnection();
  try {
    for (const stmt of statements) {
      if (stmt.trim()) {
        await conn.query(stmt);
      }
    }
  } finally {
    conn.release();
  }
}

/**
 * Load and execute the seed.sql file against the test database.
 */
async function loadSeed() {
  const p = createTestPool();
  const seedPath = path.resolve(__dirname, '..', '..', 'sql', 'seed.sql');
  const sqlContent = fs.readFileSync(seedPath, 'utf8');

  // seed.sql uses standard semicolons, no DELIMITER issues
  const conn = await p.getConnection();
  try {
    await conn.query(sqlContent);
  } finally {
    conn.release();
  }
}

/**
 * Truncate all tables for cleanup between tests.
 * Disables FK checks to allow truncation in any order.
 */
async function truncateAllTables() {
  const p = createTestPool();
  const conn = await p.getConnection();
  try {
    await conn.query('SET FOREIGN_KEY_CHECKS = 0');
    await conn.query('TRUNCATE TABLE HEALTH_SUMMARY');
    await conn.query('TRUNCATE TABLE ALERTS');
    await conn.query('TRUNCATE TABLE HEALTH_RECORD');
    await conn.query('TRUNCATE TABLE APPOINTMENT');
    await conn.query('TRUNCATE TABLE DOCTOR');
    await conn.query('TRUNCATE TABLE PATIENT');
    await conn.query('SET FOREIGN_KEY_CHECKS = 1');
  } finally {
    conn.release();
  }
}

/**
 * Close the connection pool.
 */
async function closePool() {
  if (pool) {
    await pool.end();
    pool = null;
  }
}

module.exports = {
  createTestPool,
  loadSchema,
  loadSeed,
  truncateAllTables,
  closePool,
};
