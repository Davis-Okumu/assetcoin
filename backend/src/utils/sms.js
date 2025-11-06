// src/utils/sms.js

import Twilio from 'twilio';
import config from '../config/env.js';

/**
 * Twilio client setup
 */
const client = Twilio(config.TWILIO_ACCOUNT_SID, config.TWILIO_AUTH_TOKEN);

/**
 * Send a generic SMS
 */
const sendSMS = async (to, body) => {
  try {
    await client.messages.create({
      body,
      from: config.TWILIO_PHONE_NUMBER,
      to,
    });
    console.log(`SMS sent to ${to}`);
  } catch (error) {
    console.error('SMS sending failed:', error);
    throw new Error('Failed to send SMS');
  }
};

/**
 * Send OTP via SMS
 */
const sendOTP = async (to, otp, purpose = 'Verification') => {
  const body = `Your ${purpose} OTP for Asset-Backed Coin App is: ${otp}. It expires in 5 minutes. Do not share it with anyone.`;
  await sendSMS(to, body);
};

/**
 * Send system/trading/wallet notification via SMS
 */
const sendNotificationSMS = async (to, title, message) => {
  const body = `[${title}] ${message}`;
  await sendSMS(to, body);
};

/**
 * Send KYC instruction SMS
 */
const sendKYCSMS = async (to, instructions) => {
  const body = `KYC Verification Required: ${instructions} - Asset-Backed Coin App.`;
  await sendSMS(to, body);
};

// Default export object
export default {
  sendSMS,
  sendOTP,
  sendNotificationSMS,
  sendKYCSMS,
};
