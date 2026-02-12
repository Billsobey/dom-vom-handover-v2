import { describe, it, expect } from 'vitest';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import App from '../App';

describe('Clearing Script Scenarios', () => {

	    it('Scenario 2: Verbal Offer (Standard Happy Path)', async () => {
	        render(<App />);

        // 0. Triage: Logic for New Applicant
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());

        // 1. Select Level
        fireEvent.click(screen.getByText('Undergraduate'));
        await waitFor(() => expect(screen.getByText('Choose your course of interest')).toBeInTheDocument());

        // 2. Select Course (History)
        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'V100' } });
        fireEvent.click(screen.getByText('Next'));
        await waitFor(() => expect(screen.getByText('Enter your tariff points')).toBeInTheDocument());

        // 3. Enter Grades (120 > 104)
        const input = screen.getByRole('spinbutton'); // number input
        fireEvent.change(input, { target: { value: '120' } });

        // 4. Submit
        fireEvent.click(screen.getByText('Check Eligibility'));

        // 5. Assert "Digital Offer" / Digital Offer Made
        await waitFor(() => {
            expect(screen.getByText(/Digital Offer/i)).toBeInTheDocument();
            expect(screen.getByText(/Go to UCAS Hub/i)).toBeInTheDocument();
            expect(screen.getByText(/cannot give you a formal decision until we have received your application from ucas/i)).toBeInTheDocument();
            expect(screen.getByText(/only apply for one course at a time/i)).toBeInTheDocument();
        });
    });

    it('Scenario 3: Non-Verbal Offer (Interview Required)', async () => {
        const user = userEvent.setup();
        render(<App />);

        // 0. Triage
        await user.click(screen.getByText('United Kingdom'));
        await user.click(screen.getByText('Apply for a course (Clearing)'));
        await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());

        // Select Level
        await user.click(screen.getByText('Undergraduate'));
        await waitFor(() => expect(screen.getByText('Choose your course of interest')).toBeInTheDocument());

        // Select Nursing
        const select = screen.getByRole('combobox');
        await user.selectOptions(select, 'B741');

        // Click Next
        await user.click(screen.getByText('Next'));
        await waitFor(() => expect(screen.getByText('Enter your tariff points')).toBeInTheDocument());

        // Enter Grades (130)
        const input = screen.getByRole('spinbutton');
        await user.clear(input);
        await user.type(input, '130');

        // Submit
        await user.click(screen.getByText('Check Eligibility'));

        // Assert
        // We expect the Interview card
        await waitFor(() => {
            // Debug if failing
            if (!screen.queryByText(/short interview/i)) {
                screen.debug();
            }
            expect(screen.getByText(/short interview/i)).toBeInTheDocument();
            expect(screen.getByRole('button', { name: /Wait for Contact/i })).toBeInTheDocument();
        });
    });

    it('Scenario 5: Rejection (Tariff Not Met)', async () => {
        render(<App />);

        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());

        fireEvent.click(screen.getByText('Undergraduate'));
        await waitFor(() => expect(screen.getByText('Choose your course of interest')).toBeInTheDocument());

        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'C800' } });
        fireEvent.click(screen.getByText('Next'));
        await waitFor(() => expect(screen.getByText('Enter your tariff points')).toBeInTheDocument());

        // Enter Low Grades (40 < 112)
        fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '40' } });
        fireEvent.click(screen.getByText('Check Eligibility'));

        await waitFor(() => {
            expect(screen.getByText(/Cannot make you an offer/i)).toBeInTheDocument();
            expect(screen.getByText(/See Foundation Options/i)).toBeInTheDocument();
        });
    });
});
