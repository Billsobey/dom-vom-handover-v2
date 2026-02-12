
import { describe, it, expect, vi } from 'vitest';
import { SCENARIOS } from '../data/Scenarios';
import { MockSalesforce } from '../services/MockSalesforce';

describe('MockSalesforce Check Applicant', () => {
  it('returns FOUND for existing U/F specific user', async () => {
    // Sarah Smith is U/F
    const user = SCENARIOS.test_users.find(u => u.name === 'Sarah Smith');
    const result = await MockSalesforce.checkApplicant(user.id);
    expect(result.status).toBe('FOUND');
    expect(result.data.currentStatus).toBe('U/F');
  });

  it('returns FOUND for existing C/F user', async () => {
    // John Doe is C/F
    const user = SCENARIOS.test_users.find(u => u.name === 'John Doe');
    const result = await MockSalesforce.checkApplicant(user.id);
    expect(result.status).toBe('FOUND');
    expect(result.data.currentStatus).toBe('C/F');
  });

  it('returns NOT_FOUND for unknown id', async () => {
    const result = await MockSalesforce.checkApplicant('9999999');
    expect(result.status).toBe('NOT_FOUND');
  });
});

describe('MockSalesforce Decision Logic (v3)', () => {
  it('returns VERBAL_OFFER_MADE for tariff met on standard GREEN course', async () => {
    // V100 History requires 64pts, GREEN script
    const result = await MockSalesforce.makeDecision('V100', 70);
    expect(result.outcome).toBe('VERBAL_OFFER_MADE');
  });

  it('returns INTERVIEW_NEEDED for tariff met on RED course (e.g. Nursing)', async () => {
    // B741 Nursing requires 64pts, RED script
    const result = await MockSalesforce.makeDecision('B741', 70);
    expect(result.outcome).toBe('INTERVIEW_NEEDED');
  });

  it('returns NON_VERBAL_OFFER for borderline "near miss"', async () => {
    // V100 History requires 64. We give 56 (8 points diff)
    const result = await MockSalesforce.makeDecision('V100', 56);
    expect(result.outcome).toBe('NON_VERBAL_OFFER');
  });

  it('returns REJECT for significant miss', async () => {
    // V100 History requires 64. We give 40.
    const result = await MockSalesforce.makeDecision('V100', 40);
    expect(result.outcome).toBe('REJECT');
  });
});
