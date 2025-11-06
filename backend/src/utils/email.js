// src/utils/email.js

import nodemailer from 'nodemailer';
import config from '../config/env.js';

/**
 * Create a reusable transporter object using SMTP
 */
const transporter = nodemailer.createTransport({
  host: config.EMAIL_HOST,      // SMTP host
  port: config.EMAIL_PORT,      // SMTP port
  secure: config.EMAIL_SECURE,  // true for 465, false for other ports
  auth: {
    user: config.EMAIL_USER,    // SMTP user
    pass: config.EMAIL_PASS,    // SMTP password
  },
});

/**
 * Send a generic email
 * @param {string} to - recipient email
 * @param {string} subject - email subject
 * @param {string} html - email HTML content
 * @returns {Promise<void>}
 */
export const sendEmail = async (to, subject, html) => {
  try {
    await transporter.sendMail({
      from: `"Asset-Backed Coin App" <${config.EMAIL_USER}>`,
      to,
      subject,
      html,
    });
    console.log(`Email sent to ${to}`);
  } catch (error) {
    console.error('Email sending failed:', error);
    throw new Error('Failed to send email');
  }
};

/**
 * Send OTP email for verification
 * @param {string} to - recipient email
 * @param {string} otp - OTP code
 * @param {string} purpose - purpose of OTP ('Signup', 'Reset Password', 'KYC Verification', etc.)
 * @returns {Promise<void>}
 */
export const sendOTPEmail = async (to, otp, purpose = 'Verification') => {
  const html = `
    <div style="font-family: Arial, sans-serif; line-height: 1.5;">
      <h2>${purpose} OTP</h2>
      <p>Use the following One-Time Password (OTP) to complete your ${purpose.toLowerCase()} process:</p>
      <h1 style="letter-spacing: 5px;">${otp}</h1>
      <p>This OTP will expire in 5 minutes. Do not share it with anyone.</p>
      <p>— Asset-Backed Coin App Team</p>
    </div>
  `;
  await sendEmail(to, `${purpose} OTP`, html);
};

/**
 * Send notification emails (system updates, trading alerts, wallet notifications)
 * @param {string} to - recipient email
 * @param {string} title - email title
 * @param {string} message - email message/body
 * @returns {Promise<void>}
 */
export const sendNotificationEmail = async (to, title, message) => {
  const html = `
    <div style="font-family: Arial, sans-serif; line-height: 1.5;">
      <h2>${title}</h2>
      <p>${message}</p>
      <p>— Asset-Backed Coin App Team</p>
    </div>
  `;
  await sendEmail(to, title, html);
};

/**
 * Send KYC verification email
 * @param {string} to - recipient email
 * @param {string} instructions - KYC instructions for the user
 * @returns {Promise<void>}
 */
export const sendKYCEmail = async (to, instructions) => {
  const html = `
    <div style="font-family: Arial, sans-serif; line-height: 1.5;">
      <h2>KYC Verification Required</h2>
      <p>${instructions}</p>
      <p>Ensure you submit valid documents to get your account verified.</p>
      <p>— Asset-Backed Coin App Team</p>
    </div>
  `;
  await sendEmail(to, 'KYC Verification', html);
};
