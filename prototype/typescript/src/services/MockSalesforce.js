/**
 * MockSalesforce.js
 * Simulates the backend logic for Digital Offers.
 * 
 * Uses CourseData.js for real course data from Lowest_Tariff_Link.json
 * Falls back to Scenarios.js for test courses not in the JSON.
 * 
 * Capabilities:
 * 1. checkApplicant(id): Simulates lookup of existing students.
 * 2. makeDecision(courseCode, tariffPoints): Process decision with cross-sell/up-sell logic.
 */

import { SCENARIOS, COURSES, TARIFF_TABLE } from '../data/Scenarios';
import CourseData from './CourseData';

/**
 * Mock Clearing Registrants - Simulates students who have already:
 * - Registered for Clearing in advance via web form
 * - Made a previous enquiry
 * - Applied in a previous cycle
 */
const CLEARING_REGISTRANTS = [
    {
        ucasId: '1234567890',
        fullName: 'Emily Thompson',
        email: 'emily.thompson@example.com',
        mobile: '07712 345678',
        dob: '2006-03-15',
        courseInterest: 'V100',
        source: 'advance_registration'
    },
    {
        ucasId: '0987654321',
        fullName: 'James Wilson',
        email: 'james.wilson@example.com',
        mobile: '07798 654321',
        dob: '2006-08-22',
        courseInterest: 'G407',
        source: 'previous_enquiry'
    },
    {
        ucasId: '5555555555',
        fullName: 'Sophie Roberts',
        email: 'sophie.r@example.com',
        mobile: '07700 123456',
        dob: '2006-01-10',
        courseInterest: 'B741',
        source: 'advance_registration'
    }
];

export const MockSalesforce = {
    /**
     * Searches for an existing record by UCAS Personal ID.
     * Used after a positive offer to pre-populate details.
     * @param {string} ucasId - 10-digit UCAS Personal ID
     * @returns {Promise<Object>} - Match result with registrant data or null
     */
    searchByUcasId: async (ucasId) => {
        await new Promise(resolve => setTimeout(resolve, 600));
        
        const normalised = ucasId.replace(/\s/g, '');
        const registrant = CLEARING_REGISTRANTS.find(r => r.ucasId === normalised);
        
        if (registrant) {
            console.log(`[MockSalesforce] Found registrant: ${registrant.fullName}`);
            return { 
                status: 'FOUND', 
                data: registrant,
                source: registrant.source 
            };
        }
        
        console.log(`[MockSalesforce] No registrant found for UCAS ID: ${ucasId}`);
        return { status: 'NOT_FOUND' };
    },

    /**
     * Creates or updates a Clearing Enquiry record.
     * @param {Object} details - Student details
     * @returns {Promise<Object>} - Confirmation with enquiry ID
     */
    createClearingEnquiry: async (details) => {
        await new Promise(resolve => setTimeout(resolve, 500));
        
        const enquiryId = `CLR-${Date.now().toString().slice(-6)}`;
        console.log(`[MockSalesforce] Created Clearing Enquiry: ${enquiryId}`, details);
        
        return {
            status: 'CREATED',
            enquiryId,
            emailSent: true,
            details
        };
    },

    /**
     * Checks if an applicant exists in the simulated CRM.
     * @param {string} identifier - Student ID or Email
     * @returns {Promise<Object>} - The applicant object or null
     */
    checkApplicant: async (identifier) => {
        // Simulate network delay
        await new Promise(resolve => setTimeout(resolve, 800));

        const existingUser = SCENARIOS.test_users.find(u => u.id === identifier);
        if (existingUser) {
            console.log(`[MockSalesforce] Found user: ${existingUser.name}`);
            return { status: 'FOUND', data: existingUser };
        }

        console.log(`[MockSalesforce] User not found: ${identifier}`);
        return { status: 'NOT_FOUND' };
    },

    /**
     * Processes the rules engine to determine an offer.
     * Uses real course data from Lowest_Tariff_Link.json via CourseData service.
     * Falls back to Scenarios.js for test courses.
     * 
     * @param {string} courseCode - e.g., 'N420'
     * @param {number} tariffPoints - e.g., 120
     * @returns {Promise<Object>} - The decision with cross-sell/up-sell info
     */
    makeDecision: async (courseCode, tariffPoints) => {
        await new Promise(resolve => setTimeout(resolve, 800));

        // Try CourseData first (real JSON data)
        let course = CourseData.getCourse(courseCode);
        let useFallback = false;

        // Fallback to Scenarios.js for test courses
        if (!course) {
            const fallbackCourse = COURSES.find(c => c.code === courseCode);
            if (fallbackCourse) {
                useFallback = true;
                course = {
                    code: fallbackCourse.code,
                    name: fallbackCourse.name,
                    isOpen: true,
                    tariffPoints: TARIFF_TABLE[courseCode] || 100,
                    routeType: fallbackCourse.isHealth ? 'INTERVIEW' : 'VERBAL_OFFER',
                    scriptType: fallbackCourse.isHealth ? 'RED' : 'GREEN',
                    gcseRequirements: null,
                    crossSellOptions: [],
                    isFoundation: false,
                    academicCallRequired: false
                };
            }
        }

        if (!course) {
            return {
                outcome: 'ERROR',
                reason: 'Course not found.',
                course: courseCode,
                courseCode
            };
        }

        const baseResult = {
            course: courseCode,
            courseCode,
            courseName: course.name,
            isOpen: course.isOpen,
            gcseRequirements: course.gcseRequirements,
            scriptType: course.scriptType,
            routeType: course.routeType,
            academicCallRequired: course.academicCallRequired
        };

        // CH-OUT-25: Course availability check
        if (!course.isOpen) {
            const crossSellOptions = CourseData.getCrossSellOptions(courseCode);
            return {
                ...baseResult,
                outcome: 'COURSE_CLOSED',
                reason: 'This course is not currently accepting applications.',
                crossSellOptions
            };
        }

        // CH-OUT-27: Up-sell check for foundation applicants
        if (course.isFoundation && course.tariffPoints && tariffPoints >= course.tariffPoints) {
            const upSellCourse = CourseData.checkUpSell(courseCode, tariffPoints);
            if (upSellCourse) {
                return {
                    ...baseResult,
                    outcome: 'UPSELL_OPPORTUNITY',
                    reason: `Tariff exceeds foundation requirements. Student may qualify for ${upSellCourse.name}.`,
                    upSellCourse: {
                        code: upSellCourse.code,
                        name: upSellCourse.name,
                        tariffPoints: upSellCourse.tariffPoints
                    }
                };
            }
        }

        // Check tariff requirements
        const requiredPoints = course.tariffPoints;
        if (!requiredPoints) {
            // No tariff data - refer to admissions
            return {
                ...baseResult,
                outcome: 'REFER_ADMISSIONS',
                reason: 'No tariff information available. Refer to Admissions.'
            };
        }

        console.log(`[MockSalesforce] Checking ${tariffPoints} vs Required ${requiredPoints} for ${course.name}`);

        if (tariffPoints >= requiredPoints) {
            // CH-OUT-26: Route based on script type
            switch (course.routeType) {
                case 'INTERVIEW':
                    return {
                        ...baseResult,
                        outcome: 'INTERVIEW_NEEDED',
                        reason: 'Academic criteria met. Interview required.'
                    };
                case 'PORTFOLIO':
                    return {
                        ...baseResult,
                        outcome: 'PORTFOLIO_NEEDED',
                        reason: 'Academic criteria met. Portfolio review required.'
                    };
                case 'REFER':
                    return {
                        ...baseResult,
                        outcome: 'REFER_ADMISSIONS',
                        reason: 'Refer to Admissions team.'
                    };
                case 'VERBAL_OFFER':
                default:
                    return {
                        ...baseResult,
                        outcome: 'VERBAL_OFFER_MADE',
                        reason: 'Tariff met. Eligible for verbal offer.'
                    };
            }
        } else {
            // Tariff not met
            const gap = requiredPoints - tariffPoints;
            const crossSellOptions = CourseData.getCrossSellOptions(courseCode);

            // Near miss (within 8 points) - non-verbal offer
            if (gap <= 8) {
                return {
                    ...baseResult,
                    outcome: 'NON_VERBAL_OFFER',
                    reason: 'Near miss. Referred to Admissions Tutor.',
                    tariffGap: gap,
                    crossSellOptions
                };
            }

            // CH-OUT-24: Cross-sell for rejection
            return {
                ...baseResult,
                outcome: 'REJECT',
                reason: 'Tariff not met.',
                tariffGap: gap,
                crossSellOptions
            };
        }
    }
};
