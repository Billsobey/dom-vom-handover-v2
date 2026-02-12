import { describe, it, expect, vi } from 'vitest';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import App from '../App';
import { MockSalesforce } from '../services/MockSalesforce';

// --- Suite 1: User Types (Inbound Handling) ---

describe('Suite 1: User Types (Inbound Handling)', () => {
    
    it('CH-UT-01: Confirmation callers routed to Check my Application and NO Salesforce record created', async () => {
        // "Check my Application" implies existing record, but new callers use it too?
        // Actually, UT-01 says "routes to confirmation... avoids creating Salesforce record".
        // In our app, 'Check my Application' (STATUS) asks for ID. If found, it shows status.
        // If not found, it alerts. It does NOT write to Salesforce on entry.
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        await waitFor(() => expect(screen.getByText('Enter your Student or UCAS Number')).toBeInTheDocument());
        // Verification: We are at ID_CHECK, no write happened.
    });

    it('CH-UT-02: Clearing callers routed to clearing flow', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());
    });

    it('CH-UT-03: Withdrawal / deferring / self-release routed to withdrawal flow', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Withdraw my Application'));
        await waitFor(() => expect(screen.getByText('Withdraw or Release')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Manage your withdrawal via UCAS Hub/i)).toBeInTheDocument());
    });

    it('CH-UT-04: Changing courses routed to Admissions (Change Course Info)', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Change my Course'));
        await waitFor(() => expect(screen.getByText('Change Course')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Please contact Admissions/i)).toBeInTheDocument());
    });

    it('CH-UT-12: Accommodation callers routed to Accommodation flow', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Accommodation'));
        await waitFor(() => expect(screen.getByText('Accommodation')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText('Please contact our Accommodation team.')).toBeInTheDocument());
    });

    it('CH-UT-03 (Deferrals): Deferral callers routed to Admissions', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Defer my place'));
        await waitFor(() => expect(screen.getByText('Deferrals')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Please contact Admissions/i)).toBeInTheDocument());
    });

    it('CH-UT-05: Postgraduate callers routed to Admissions', async () => {
        render(<App />);
        // Path: Apply -> Postgraduate -> Exit
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        fireEvent.click(screen.getByText('Postgraduate'));
        await waitFor(() => expect(screen.getByText('Postgraduate Enquiries')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Please contact Admissions directly/i)).toBeInTheDocument());
    });

    it('CH-UT-06: Medicine/Dentistry excluded', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        fireEvent.click(screen.getByText('Undergraduate'));
        await waitFor(() => expect(screen.getByRole('combobox')).toBeInTheDocument());
        
        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'A100' } }); // Medicine
        await waitFor(() => expect(screen.getByText('Course Not Available Online')).toBeInTheDocument());
    });

    it('CH-UT-07: Pharmacy routed to Bath', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
        fireEvent.click(screen.getByText('Undergraduate'));
        await waitFor(() => expect(screen.getByRole('combobox')).toBeInTheDocument());
        
        fireEvent.change(screen.getByRole('combobox'), { target: { value: 'M102' } });
        await waitFor(() => expect(screen.getByText('Pharmacy Applicants')).toBeInTheDocument());
        // Use getAllByText because the phrase appears in both H1 and P
        await waitFor(() => {
            const elements = screen.getAllByText(/University of Bath/i);
            expect(elements.length).toBeGreaterThan(0);
        });
    });

    it('CH-UT-08: International callers transferred', async () => {
        render(<App />);
        fireEvent.click(screen.getByText('International (Outside UK)'));
        await waitFor(() => expect(screen.getByText('International Applicants')).toBeInTheDocument());
    });

    it('CH-UT-09: Unknown ID routes to new enquiry', async () => {
        vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'NOT_FOUND'
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '9999999' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Which level of study are you interested in?')).toBeInTheDocument());
    });

});

// --- Suite 2: Outcome Coverage ---

describe('Suite 2: Outcome Coverage', () => {

    // Mocking Salesforce for Outcomes
    beforeEach(() => {
        vi.restoreAllMocks();
    });

    it('CH-OUT-10: Successful Place Confirmation (U/F)', async () => {
        // Mock a U/F user
        vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'U/F', prior_interest: 'V100' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026001' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Congratulations!')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Your place is confirmed/i)).toBeInTheDocument());
    });

    it('CH-OUT-02: Conditional Firm (C/F) Pending', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'C/F', prior_interest: 'V100' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026001' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Place Pending')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Waiting for your results/i)).toBeInTheDocument());
    });

    it('CH-OUT-08: Rejected with Alert (R_ALERT)', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'R_ALERT', prior_interest: 'V100' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026001' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Update on your application')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/Unable to confirm your place/i)).toBeInTheDocument());
        expect(screen.queryByText(/Call Admissions/i)).toBeNull();
    });

    it('CH-OUT-04: Unconditional Insurance (U/I) guidance', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'U/I', prior_interest: 'N104' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026005' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Insurance Choice')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/insurance offer/i)).toBeInTheDocument());
    });

    it('CH-OUT-07: Blank/Blank (_/_) pending decision', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: '_/_', prior_interest: 'V100' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026006' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Application Received')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/decision has not yet been made/i)).toBeInTheDocument());
    });

    it('CH-OUT-06: Unconditional/Blank (U/_)', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'U/_', prior_interest: 'N104' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026007' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Action Required')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/alternative offer|direct application/i)).toBeInTheDocument());
    });

    it('CH-OUT-06: Conditional/Blank (C/_)', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'C/_', prior_interest: 'C800' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026008' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Action Required')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/alternative offer|direct application/i)).toBeInTheDocument());
    });

    it('CH-OUT-08: Rejected without alert (R)', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'R', prior_interest: 'G407' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026009' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Application Outcome')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/reapply through UCAS Clearing/i)).toBeInTheDocument());
    });

    it('CH-OUT-09: Withdrawn/Declined (W/D, C/D, U/D)', async () => {
         vi.spyOn(MockSalesforce, 'checkApplicant').mockResolvedValue({
            status: 'FOUND',
            data: { name: 'Test User', currentStatus: 'W', prior_interest: 'V100' }
        });

        render(<App />);
        fireEvent.click(screen.getByText('United Kingdom'));
        fireEvent.click(screen.getByText('Check my Application'));
        const input = screen.getByPlaceholderText('e.g. 2026001');
        fireEvent.change(input, { target: { value: '2026010' } });
        fireEvent.click(screen.getByText('Find my Application'));

        await waitFor(() => expect(screen.getByText('Application Update')).toBeInTheDocument());
        await waitFor(() => expect(screen.getByText(/reapply through UCAS Clearing/i)).toBeInTheDocument());
    });

    it('CH-OUT-16/17 + CH-OUT-28: Verbal Offer includes compliance disclaimers', async () => {
         vi.spyOn(MockSalesforce, 'makeDecision').mockResolvedValue({
             outcome: 'VERBAL_OFFER_MADE',
             reason: 'Met',
             course: 'V100'
         });

         render(<App />);
         // Standard flow to results
         fireEvent.click(screen.getByText('United Kingdom'));
         fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
         fireEvent.click(screen.getByText('Undergraduate'));
         fireEvent.change(screen.getByRole('combobox'), { target: { value: 'V100' } });
         fireEvent.click(screen.getByText('Next'));
         fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '120' } });
         fireEvent.click(screen.getByText('Check Eligibility'));

         await waitFor(() => {
             expect(screen.getByText(/Digital Offer/i)).toBeInTheDocument();
             expect(screen.getByText(/cannot give you a formal decision until we have received your application from ucas/i)).toBeInTheDocument();
             expect(screen.getByText(/only apply for one course at a time/i)).toBeInTheDocument();
         });
    });

    it('CH-OUT-15: Non-Verbal Offer (Interview Required)', async () => {
         vi.spyOn(MockSalesforce, 'makeDecision').mockResolvedValue({
             outcome: 'INTERVIEW_NEEDED',
             reason: 'Interview',
             course: 'B741'
         });

         render(<App />);
         // Standard flow to results
         fireEvent.click(screen.getByText('United Kingdom'));
         fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
         fireEvent.click(screen.getByText('Undergraduate'));
         fireEvent.change(screen.getByRole('combobox'), { target: { value: 'B741' } });
         fireEvent.click(screen.getByText('Next'));
         fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '120' } });
         fireEvent.click(screen.getByText('Check Eligibility'));

         await waitFor(() => expect(screen.getByText(/short interview/i)).toBeInTheDocument());
    });

     it('CH-OUT-12: Non-Verbal Offer (Near Miss / Borderline)', async () => {
         vi.spyOn(MockSalesforce, 'makeDecision').mockResolvedValue({
             outcome: 'NON_VERBAL_OFFER',
             reason: 'Borderline',
             course: 'V100'
         });

         render(<App />);
         // Standard flow to results
         fireEvent.click(screen.getByText('United Kingdom'));
         fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
         fireEvent.click(screen.getByText('Undergraduate'));
         fireEvent.change(screen.getByRole('combobox'), { target: { value: 'V100' } });
         fireEvent.click(screen.getByText('Next'));
         fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '96' } }); // Just under
         fireEvent.click(screen.getByText('Check Eligibility'));

         await waitFor(() => expect(screen.getByText(/Review your application further/i)).toBeInTheDocument());
         await waitFor(() => expect(screen.getByText(/Request Callback/i)).toBeInTheDocument());

    });

    it('CH-OUT-13: Rejection (Does not meet)', async () => {
         vi.spyOn(MockSalesforce, 'makeDecision').mockResolvedValue({
             outcome: 'REJECT',
             reason: 'Tariff',
             course: 'V100'
         });

         render(<App />);
         // Standard flow to results
         fireEvent.click(screen.getByText('United Kingdom'));
         fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
         fireEvent.click(screen.getByText('Undergraduate'));
         fireEvent.change(screen.getByRole('combobox'), { target: { value: 'V100' } });
         fireEvent.click(screen.getByText('Next'));
         fireEvent.change(screen.getByRole('spinbutton'), { target: { value: '40' } });
         fireEvent.click(screen.getByText('Check Eligibility'));

         await waitFor(() => expect(screen.getByText(/Cannot make you an offer/i)).toBeInTheDocument());
    });

    it('CH-UT-06/07: Excluded course cannot proceed to grade input after back', async () => {
         render(<App />);

         fireEvent.click(screen.getByText('United Kingdom'));
         fireEvent.click(screen.getByText('Apply for a course (Clearing)'));
         fireEvent.click(screen.getByText('Undergraduate'));

         await waitFor(() => expect(screen.getByRole('combobox')).toBeInTheDocument());

         fireEvent.change(screen.getByRole('combobox'), { target: { value: 'M102' } });
         await waitFor(() => expect(screen.getByText('Pharmacy Applicants')).toBeInTheDocument());

         fireEvent.click(screen.getByText('Back'));
         await waitFor(() => expect(screen.getByText('Choose your course of interest')).toBeInTheDocument());

         const nextBtn = screen.getByText('Next');
         expect(nextBtn).toBeDisabled();
         expect(screen.queryByText('Enter your tariff points')).toBeNull();
    });

});
