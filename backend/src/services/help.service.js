class HelpService {
  constructor() {
    // Predefined help guides and FAQs
    this.guides = [
      {
        id: 1,
        title: "What is Tokenization?",
        content:
          "Tokenization is the process of converting your real-world assets into digital tokens that can be traded or used as collateral on a secure blockchain.",
      },
      {
        id: 2,
        title: "How do I use my assets for liquidity?",
        content:
          "You can list your tokenized assets on the marketplace and sell a portion of the tokens to access liquidity while retaining ownership of the remaining tokens.",
      },
      {
        id: 3,
        title: "Getting Started",
        content: "Step-by-step guide to create an account, complete KYC, and start tokenizing your assets.",
      },
    ];

    this.faqs = [
      {
        id: 1,
        question: "How long does KYC verification take?",
        answer: "KYC verification usually takes between 24-48 hours once all required documents are submitted.",
      },
      {
        id: 2,
        question: "Can I cancel a token sale?",
        answer:
          "Yes, you can cancel pending token sale orders, provided they have not yet been executed on the marketplace.",
      },
      {
        id: 3,
        question: "Is my personal information safe?",
        answer:
          "Yes. All personal data and documents are stored securely and encrypted according to industry standards.",
      },
    ];

    this.supportContacts = [
      { type: "Email", value: "support@assetcoin.com" },
      { type: "Phone", value: "+254 700 000 000" },
      { type: "In-App Chat", value: "Available via Help & Support tab" },
    ];
  }

  /**
   * Get all help guides
   */
  async getGuides() {
    // Could be expanded to fetch from database in the future
    return this.guides;
  }

  /**
   * Get all FAQs
   */
  async getFaqs() {
    return this.faqs;
  }

  /**
   * Get support contact information
   */
  async getSupportContacts() {
    return this.supportContacts;
  }

  /**
   * Search guides by keyword
   * @param {string} keyword
   */
  async searchGuides(keyword) {
    if (!keyword) return this.guides;
    const lowerKeyword = keyword.toLowerCase();
    return this.guides.filter(
      (guide) =>
        guide.title.toLowerCase().includes(lowerKeyword) ||
        guide.content.toLowerCase().includes(lowerKeyword)
    );
  }

  /**
   * Search FAQs by keyword
   * @param {string} keyword
   */
  async searchFaqs(keyword) {
    if (!keyword) return this.faqs;
    const lowerKeyword = keyword.toLowerCase();
    return this.faqs.filter(
      (faq) =>
        faq.question.toLowerCase().includes(lowerKeyword) ||
        faq.answer.toLowerCase().includes(lowerKeyword)
    );
  }
}

export const helpService = new HelpService();
