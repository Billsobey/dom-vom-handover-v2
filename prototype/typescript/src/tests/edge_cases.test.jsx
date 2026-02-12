import { describe, it, expect, vi } from 'vitest';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import App from '../App';

// Mock the simulated delay
vi.mock('../services/MockSalesforce', () => ({
    MockSalesforce: {
        checkApplicant: vi.fn(),
        makeDecision: vi.fn()
    }
}));

describe('Clearing Script Edge Cases', () => {

    it('International Applicant Exit', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('International (Outside UK)'));

        await waitFor(() => {
            expect(screen.getByText('International Applicants')).toBeInTheDocument();
            expect(screen.getByText(/International Admissions team/i)).toBeInTheDocument();
        });
    });

    it('Withdrawal Information', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Withdraw my Application'));

        await waitFor(() => {
            expect(screen.getByText('Withdraw or Release')).toBeInTheDocument();
        });
    });

    it('Course Exclusion: Pharmacy', async () => {
        render(<App />);

        // Navigation
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        fireEvent.click(screen.getByText('Undergraduate'));

        await waitFor(() => expect(screen.getByRole('combobox')).toBeInTheDocument());

        // Trigger Change - explicitly waiting for the event loop
        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'M102' } });

        await waitFor(() => {
            try {
                expect(screen.getByText('Pharmacy Applicants')).toBeInTheDocument();
            } catch (e) {
                console.log('Pharmacy Test Failed. Current DOM:');
                screen.debug();
                throw e;
            }
        });
    });

    it('Course Exclusion: Medicine/Dentistry', async () => {
        render(<App />);

        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        fireEvent.click(screen.getByText('Undergraduate'));

        await waitFor(() => expect(screen.getByRole('combobox')).toBeInTheDocument());

        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'A100' } });

        await waitFor(() => {
            expect(screen.getByText('Course Not Available Online')).toBeInTheDocument();
        });
    });
});
