import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { OfferCard } from '../components/OfferCard';

describe('OfferCard Component', () => {

  describe('Core outcomes', () => {
    it('renders digital offer for VERBAL_OFFER_MADE status', () => {
      render(<OfferCard status="VERBAL_OFFER_MADE" courseName="Test Course" courseCode="TEST" />);
      
      // Should display key UI elements
      expect(screen.getByText(/Great news!/i)).toBeInTheDocument();
      expect(screen.getByText(/Test Course/i)).toBeInTheDocument();
      expect(screen.getByText(/Digital Offer/i)).toBeInTheDocument();
    });

    it('renders interview message for INTERVIEW_NEEDED status', () => {
      render(<OfferCard 
        status="INTERVIEW_NEEDED" 
        courseName="Nursing - BSc (Hons)" 
        courseCode="B741" 
      />);
      expect(screen.getByText(/next step is a short interview/i)).toBeInTheDocument();
    });

    it('renders rejection for REJECT status', () => {
      render(<OfferCard 
        status="REJECT" 
        courseName="Psychology - BSc (Hons)" 
        courseCode="C800" 
      />);
      expect(screen.getByText(/cannot make you an offer/i)).toBeInTheDocument();
    });
  });

  describe('New outcome types (CH-OUT-25/26)', () => {
    it('renders portfolio message for PORTFOLIO_NEEDED status', () => {
      render(<OfferCard 
        status="PORTFOLIO_NEEDED" 
        courseName="Fine Art - BA (Hons)" 
        courseCode="W100" 
      />);
      expect(screen.getByText(/portfolio review/i)).toBeInTheDocument();
      expect(screen.getByText(/Fine Art/)).toBeInTheDocument();
    });

    it('renders referral message for REFER_ADMISSIONS status', () => {
      render(<OfferCard 
        status="REFER_ADMISSIONS" 
        courseName="Business - BA (Hons)" 
        courseCode="N104"
        message="Non-standard qualifications require specialist review" 
      />);
      expect(screen.getByText(/enquiry needs specialist review/i)).toBeInTheDocument();
    });

    it('renders course closed with alternatives for COURSE_CLOSED status', () => {
      const crossSellOptions = [
        { name: 'Sociology - BA (Hons)', code: 'L300', tariffPoints: 64 },
        { name: 'Politics - BA (Hons)', code: 'L200', tariffPoints: 72 }
      ];
      render(<OfferCard 
        status="COURSE_CLOSED" 
        courseName="Psychology - BSc (Hons)" 
        courseCode="C800"
        crossSellOptions={crossSellOptions}
      />);
      expect(screen.getByText(/now full for this year/i)).toBeInTheDocument();
      expect(screen.getByText(/Sociology/)).toBeInTheDocument();
      expect(screen.getByText(/Politics/)).toBeInTheDocument();
    });

    it('renders up-sell opportunity for UPSELL_OPPORTUNITY status', () => {
      const upSellCourse = { name: 'History - BA (Hons)', code: 'V100', tariffPoints: 64 };
      render(<OfferCard 
        status="UPSELL_OPPORTUNITY" 
        courseName="History with Foundation - BA (Hons)" 
        courseCode="V101"
        upSellCourse={upSellCourse}
      />);
      expect(screen.getByText(/exceed the requirements/i)).toBeInTheDocument();
      expect(screen.getByText(/Apply for Direct Entry/i)).toBeInTheDocument();
    });
  });

  describe('GCSE requirements display (CH-OUT-23)', () => {
    it('displays GCSE requirements when provided on verbal offer', () => {
      render(<OfferCard 
        status="VERBAL_OFFER_MADE" 
        courseName="Nursing - BSc (Hons)" 
        courseCode="B741"
        gcseRequirements="Grade C/4 in English and Maths required" 
      />);
      expect(screen.getByText(/GCSE requirements/i)).toBeInTheDocument();
      expect(screen.getByText(/Grade C\/4 in English and Maths/i)).toBeInTheDocument();
    });

    it('does not display GCSE section when not provided', () => {
      render(<OfferCard 
        status="VERBAL_OFFER_MADE" 
        courseName="History - BA (Hons)" 
        courseCode="V100"
      />);
      expect(screen.queryByText(/GCSE requirements/i)).not.toBeInTheDocument();
    });
  });

  describe('Cross-sell options display (CH-OUT-24)', () => {
    it('displays cross-sell options on rejection', () => {
      const crossSellOptions = [
        { name: 'Foundation Year', code: 'F100' }
      ];
      render(<OfferCard 
        status="REJECT" 
        courseName="Psychology - BSc (Hons)" 
        courseCode="C800"
        crossSellOptions={crossSellOptions}
      />);
      expect(screen.getByText(/Foundation Year/i)).toBeInTheDocument();
    });
  });
});
