import { describe, it, expect, vi } from 'vitest';
import { render, screen, fireEvent, waitFor, within } from '@testing-library/react';
import App from '../App';
import { MockSalesforce } from '../services/MockSalesforce';

describe('Agent View (VOM) Script Panel', () => {
  it('renders alert reason in script for R_ALERT status', async () => {
    vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
      status: 'FOUND',
      data: {
        name: 'Test User',
        currentStatus: 'R_ALERT',
        prior_interest: 'B741',
        alertReason: 'Safeguarding check required'
      }
    });

    render(<App />);

    fireEvent.click(screen.getByRole('button', { name: 'Agent View (VOM)' }));
    fireEvent.click(screen.getByRole('button', { name: 'United Kingdom' }));
    fireEvent.click(screen.getByRole('button', { name: 'Check my Application' }));

    const input = screen.getByPlaceholderText('e.g. 2026001');
    fireEvent.change(input, { target: { value: '2026003' } });
    fireEvent.click(screen.getByRole('button', { name: 'Find my Application' }));

    await waitFor(() => {
      expect(screen.getByText(/Safeguarding check required/i)).toBeInTheDocument();
    });
  });

  it('renders offer script with course code for a verbal offer', async () => {
    vi.spyOn(MockSalesforce, 'makeDecision').mockResolvedValue({
      outcome: 'VERBAL_OFFER_MADE',
      reason: 'Tariff met.',
      courseCode: 'V100',
      courseName: 'BA (Hons) History'
    });

    render(<App />);

    fireEvent.click(screen.getByRole('button', { name: 'Agent View (VOM)' }));

    fireEvent.click(screen.getByRole('button', { name: 'United Kingdom' }));
    fireEvent.click(screen.getByRole('button', { name: 'Apply for a course (Clearing)' }));
    await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());

    fireEvent.click(screen.getByRole('button', { name: 'Undergraduate' }));
    await waitFor(() => expect(screen.getByText('Choose your course of interest')).toBeInTheDocument());

    fireEvent.change(screen.getByRole('combobox'), { target: { value: 'V100' } });
    fireEvent.click(screen.getByRole('button', { name: 'Next' }));

    await waitFor(() => expect(screen.getByText('Enter your tariff points')).toBeInTheDocument());
    fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '120' } });
    fireEvent.click(screen.getByRole('button', { name: 'Check Eligibility' }));

    await waitFor(() => {
      expect(screen.getByText(/Institution Code is P60/i)).toBeInTheDocument();
      expect(screen.getByText(/Course Code is V100/i)).toBeInTheDocument();

      // Compliance/legal disclaimer must be retained in the call handler script (VOM).
      const scriptLabel = screen.getByText('Call Handler Script');
      const scriptPanel = scriptLabel.parentElement;
      expect(scriptPanel).toBeTruthy();
      const script = within(scriptPanel);
      expect(script.getByText(/cannot give you a formal decision until we have received your application from ucas/i)).toBeInTheDocument();
      expect(script.getByText(/only apply for one course at a time/i)).toBeInTheDocument();
    });
  });
});
