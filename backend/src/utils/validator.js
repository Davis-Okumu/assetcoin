// src/utils/validator.js

/**
 * Validate email format
 * @param {string} email
 * @returns {boolean}
 */
export const validateEmail = (email) => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

/**
 * Validate phone number format (simple)
 * @param {string} phone
 * @returns {boolean}
 */
export const validatePhoneNumber = (phone) => {
  const phoneRegex = /^\+?[0-9]{7,15}$/; // Supports international format
  return phoneRegex.test(phone);
};

/**
 * Validate password strength
 * @param {string} password
 * @returns {boolean}
 */
export const validatePassword = (password) => {
  // Minimum 8 chars, at least one uppercase, one lowercase, one digit, one special char
  const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$/;
  return passwordRegex.test(password);
};

/**
 * Validate National ID (Kenya style, numeric and length 8-12)
 * @param {string} id
 * @returns {boolean}
 */
export const validateNationalID = (id) => {
  const idRegex = /^[0-9]{8,12}$/;
  return idRegex.test(id);
};

/**
 * Validate asset name (non-empty, letters/numbers allowed)
 * @param {string} name
 * @returns {boolean}
 */
export const validateAssetName = (name) => {
  const nameRegex = /^[\w\s\-]{2,100}$/;
  return nameRegex.test(name);
};

/**
 * Validate numeric amount (positive, optional decimals)
 * @param {number|string} amount
 * @returns {boolean}
 */
export const validateAmount = (amount) => {
  const number = Number(amount);
  return !isNaN(number) && number >= 0;
};

/**
 * Validate token symbol (letters only, 2-5 chars)
 * @param {string} symbol
 * @returns {boolean}
 */
export const validateTokenSymbol = (symbol) => {
  const symbolRegex = /^[A-Z]{2,5}$/i;
  return symbolRegex.test(symbol);
};

/**
 * Generic non-empty string validator
 * @param {string} str
 * @returns {boolean}
 */
export const validateNonEmptyString = (str) => {
  return typeof str === "string" && str.trim().length > 0;
};

/**
 * Validate URL (for asset images or docs)
 * @param {string} url
 * @returns {boolean}
 */
export const validateURL = (url) => {
  try {
    new URL(url);
    return true;
  } catch (err) {
    return false;
  }
};
