# Digital Offer Making - Prototype App

A high-fidelity React application simulating the University of Plymouth's **Digital Clearing** process for 2026. This prototype demonstrates the full logic of the clearing script, including triage, offer calculation, and specific exit routing.

## Features

*   **Interactive Triage:** Routes applicants based on Residency (UK/Intl), Status (New/Existing), and Intent (Apply/Withdraw).
*   **High-Fidelity UI:** Implements University of Plymouth branding (Colors, Typography, Layouts) to match the vision of a premium digital service.
*   **Simulated Backend:** `MockSalesforce.js` simulates CRM lookups and the "Offer Logic" engine (Tariff checks, Interview requirements).
*   **Full Script Parity:** Handles all edge cases from the 2025 Call Handler Script:
    *   **Pharmacy:** Redirects to University of Bath.
    *   **Medicine/Dentistry:** Excluded from online offers.
    *   **International:** Redirects to International Admissions.
    *   **Postgraduate:** Redirects to Admissions.
    *   **Withdrawal/Transfers:** Provides correct advice (UCAS Hub or Agent referral).

## Getting Started

### Prerequisites

*   Node.js (v18+)
*   npm

### Installation

```bash
npm install
```

### Running the App

```bash
npm run dev
```

Open [http://localhost:5173](http://localhost:5173) in your browser.

## Testing

The prototype includes a comprehensive test suite covering standard happy paths and all edge case exclusions.

```bash
npm test
```

### Test Scenarios Covered
1.  **Standard Offer:** History (120 points).
2.  **Interview Required:** Nursing (Health/Social care logic).
3.  **Rejection:** Low tariff.
4.  **Existing Student:** "Found" status lookup (ID: 2026001).
5.  **Exclusions:** Pharmacy, Medicine, International, Withdrawal.

## Project Structure

*   `src/components`: UI Components (TileSelector, OfferCard).
*   `src/data`: Configuration for Courses and Scenarios.
*   `src/services`: Logic engine (MockSalesforce).
*   `src/tests`: Vitest specs.
