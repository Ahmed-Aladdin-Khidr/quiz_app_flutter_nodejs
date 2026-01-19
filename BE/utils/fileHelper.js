const fs = require('fs');
const path = require('path');

const DATA_DIR = path.join(__dirname, '..', 'data');

/**
 * Read JSON file from data directory
 * @param {string} filename - Name of the JSON file
 * @returns {Promise<Array|Object>} Parsed JSON data
 */
function readJSONFile(filename) {
  try {
    const filePath = path.join(DATA_DIR, filename);
    const data = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(data);
  } catch (error) {
    console.error(`Error reading ${filename}:`, error.message);
    // Return empty array for array-based files, empty object for object-based
    return filename.includes('student') || filename === 'users.json' || filename === 'quizzes.json' ? [] : {};
  }
}

/**
 * Write JSON file to data directory
 * @param {string} filename - Name of the JSON file
 * @param {Array|Object} data - Data to write
 * @returns {boolean} Success status
 * @throws {Error} If write fails
 */
function writeJSONFile(filename, data) {
  const filePath = path.join(DATA_DIR, filename);
  const jsonString = JSON.stringify(data, null, 2);
  
  try {
    // writeFileSync is synchronous and blocks until write completes
    fs.writeFileSync(filePath, jsonString, {
      encoding: 'utf8',
      flag: 'w'
    });
    return true;
  } catch (error) {
    console.error(`Error writing ${filename}:`, error.message);
    throw error;
  }
}

module.exports = {
  readJSONFile,
  writeJSONFile
};
