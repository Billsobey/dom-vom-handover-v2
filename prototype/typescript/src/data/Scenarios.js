/**
 * Scenarios.js
 * Hardcoded test data to drive the MockSalesforce simulation.
 * Updated for Offer Logic v3.
 */

export const TARIFF_TABLE = {
    'V100': 104,   // BA (Hons) History
    'C800': 112,  // BSc (Hons) Psychology
    'C801': 64,    // BSc (Hons) Psychology with Integrated Foundation
    'B741': 120,  // BSc (Hons) Adult Nursing (Interview Required)
    'N104': 96,     // BA (Hons) Business Management
    'G407': 120    // BSc (Hons) Computer Science
};

export const COURSES = [
    { 
        code: 'V100', 
        name: 'BA (Hons) History', 
        isHealth: false,
        Award__c: 'Bachelor of Arts - BA (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '3 years',
        UCAS_Code__c: 'V100',
        School_Name__c: 'School of Humanities and Performing Arts',
        Overview__c: 'Explore the past to understand the present. This course covers a wide range of historical periods and themes.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'history-ba-hons',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/history-ba-hons',
        Status__c: 'Active'
    },
    { 
        code: 'C800', 
        name: 'BSc (Hons) Psychology', 
        isHealth: false,
        Award__c: 'Bachelor of Science - BSc (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '3 years',
        UCAS_Code__c: 'C800',
        School_Name__c: 'School of Psychology',
        Overview__c: 'Study the human mind and behavior. Accredited by the British Psychological Society.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'psychology-bsc-hons',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/psychology-bsc-hons',
        Status__c: 'Active'
    },
    { 
        code: 'B741', 
        name: 'BSc (Hons) Adult Nursing', 
        isHealth: true,
        Award__c: 'Bachelor of Science - BSc (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '3 years',
        UCAS_Code__c: 'B741',
        School_Name__c: 'School of Nursing and Midwifery',
        Overview__c: 'Develop the skills and knowledge to become a registered adult nurse.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'adult-nursing-bsc-hons',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/adult-nursing-bsc-hons',
        Status__c: 'Active'
    },
    { 
        code: 'N104', 
        name: 'BA (Hons) Business Management', 
        isHealth: false,
        Award__c: 'Bachelor of Arts - BA (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '3 years',
        UCAS_Code__c: 'N104',
        School_Name__c: 'Plymouth Business School',
        Overview__c: 'Gain a broad understanding of business and management principles.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'business-management-ba-hons',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/business-management-ba-hons',
        Status__c: 'Active'
    },
    { 
        code: 'G407', 
        name: 'BSc (Hons) Computer Science', 
        isHealth: false,
        Award__c: 'Bachelor of Science - BSc (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '3 years',
        UCAS_Code__c: 'G400',
        School_Name__c: 'School of Engineering, Computing and Mathematics',
        Overview__c: 'Develop software engineering, algorithms, and AI skills.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'computer-science-bsc-hons',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/computer-science-bsc-hons',
        Status__c: 'Active'
    },
    { 
        code: 'C801', 
        name: 'BSc (Hons) Psychology with Integrated Foundation', 
        isHealth: false,
        Award__c: 'Bachelor of Science - BSc (Hons)',
        Course_Type__c: 'Undergraduate',
        Study_Mode__c: 'Full-time',
        Location__c: 'Plymouth',
        Duration__c: '4 years',
        UCAS_Code__c: 'C801',
        School_Name__c: 'School of Psychology',
        Overview__c: 'Study the human mind and behavior. This 4-year route includes a foundation year.',
        Start_Date__c: 'September 2026',
        Permalink__c: 'psychology-bsc-hons-foundation',
        Course_URL__c: 'https://www.plymouth.ac.uk/courses/undergraduate/psychology-bsc-hons-with-foundation-year',
        Status__c: 'Active'
    }
];

export const SCENARIOS = {
    test_users: [
        {
            id: '2026001',
            type: 'EXISTING_APPLICANT',
            name: 'Sarah Smith',
            email: 'sarah.smith@example.com',
            currentStatus: 'U/F', // Unconditional Firm
            prior_interest: 'V100'
        },
        {
            id: '2026002',
            type: 'RETURNER',
            name: 'John Doe',
            currentStatus: 'C/F', // Conditional Firm (Conditions pending)
            prior_interest: 'C800'
        },
        {
            id: '2026003',
            type: 'EXISTING_APPLICANT',
            name: 'Emily Davis',
            currentStatus: 'R_ALERT', // Rejected with Alert
            alertReason: 'Safeguarding check required',
            prior_interest: 'B741'
        },
        {
            id: '2026004',
            type: 'EXISTING_APPLICANT',
            name: 'Michael Brown',
            currentStatus: 'C/I', // Conditional Insurance
            prior_interest: 'N104'
        },
        {
            id: '2026005',
            type: 'EXISTING_APPLICANT',
            name: 'Amira Patel',
            currentStatus: 'U/I', // Unconditional Insurance
            prior_interest: 'C800'
        },
        {
            id: '2026006',
            type: 'EXISTING_APPLICANT',
            name: 'Tom Riley',
            currentStatus: '_/_', // Clearing application received, decision pending
            prior_interest: 'V100'
        },
        {
            id: '2026007',
            type: 'EXISTING_APPLICANT',
            name: 'Lucy Chen',
            currentStatus: 'U/_', // Unconditional / pending response
            prior_interest: 'N104'
        },
        {
            id: '2026008',
            type: 'EXISTING_APPLICANT',
            name: 'Noah Wright',
            currentStatus: 'C/_', // Conditional / pending response
            prior_interest: 'C800'
        },
        {
            id: '2026009',
            type: 'EXISTING_APPLICANT',
            name: 'Priya Singh',
            currentStatus: 'R', // Rejected without alert
            prior_interest: 'G407'
        },
        {
            id: '2026010',
            type: 'EXISTING_APPLICANT',
            name: 'Leo Martin',
            currentStatus: 'W', // Withdrawn
            prior_interest: 'V100'
        },
        {
            id: '2026011',
            type: 'EXISTING_APPLICANT',
            name: 'Grace Evans',
            currentStatus: 'D', // Declined
            prior_interest: 'N104'
        },
        {
            id: '2026012',
            type: 'EXISTING_APPLICANT',
            name: 'Hannah Moore',
            currentStatus: 'C/D', // Conditional Declined
            prior_interest: 'C800'
        },
        {
            id: '2026013',
            type: 'EXISTING_APPLICANT',
            name: 'Owen Price',
            currentStatus: 'U/D', // Unconditional Declined
            prior_interest: 'V100'
        }
    ]
};
