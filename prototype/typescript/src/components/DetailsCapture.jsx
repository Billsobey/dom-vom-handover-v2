/**
 * DetailsCapture.jsx
 * 
 * Post-offer data capture component.
 * Handles UCAS ID lookup and details collection/confirmation.
 * 
 * Flow:
 * 1. UCAS_LOOKUP - Ask for UCAS ID, attempt Salesforce match
 * 2. DETAILS_CONFIRM - Pre-populated if matched, blank form if not
 * 3. On submit - Create/update Salesforce record
 */

import React, { useState } from 'react';
import styles from './DetailsCapture.module.css';
import { MockSalesforce } from '../services/MockSalesforce';

export const DetailsCapture = ({ 
    mode, // 'lookup' | 'confirm' | 'new' | 'complete'
    courseName,
    courseCode,
    prefillData,
    onLookupComplete,
    onDetailsSubmit,
    onSkipLookup,
    onComplete,
    enquiryResult
}) => {
    const [ucasId, setUcasId] = useState('');
    const [isSearching, setIsSearching] = useState(false);
    const [searchResult, setSearchResult] = useState(null);
    
    const [formData, setFormData] = useState(prefillData || {
        fullName: '',
        dob: '',
        email: '',
        mobile: ''
    });

    const handleUcasSearch = async () => {
        if (!ucasId.trim()) return;
        
        setIsSearching(true);
        const result = await MockSalesforce.searchByUcasId(ucasId);
        setSearchResult(result);
        setIsSearching(false);
        
        if (result.status === 'FOUND') {
            onLookupComplete(result.data, ucasId);
        } else {
            onLookupComplete(null, ucasId);
        }
    };

    const handleFormChange = (field, value) => {
        setFormData(prev => ({ ...prev, [field]: value }));
    };

    const handleSubmit = (e) => {
        e.preventDefault();
        onDetailsSubmit({ ...formData, ucasId });
    };

    // UCAS Lookup screen
    if (mode === 'lookup') {
        return (
            <div className={styles.container}>
                <h2 className={styles.title}>Offer made — capturing details</h2>
                <p className={styles.subtitle}>
                    You have been made a <strong>Digital Offer</strong> for <strong>{courseName}</strong>.
                </p>
                
                <div className={styles.lookupBox}>
                    <label className={styles.label}>
                        Do you have your 10-digit UCAS Personal ID?
                    </label>
                    <div className={styles.inputGroup}>
                        <input
                            type="text"
                            value={ucasId}
                            onChange={(e) => setUcasId(e.target.value)}
                            placeholder="e.g. 1234567890"
                            className={styles.input}
                            maxLength={10}
                        />
                        <button 
                            className={styles.searchBtn}
                            onClick={handleUcasSearch}
                            disabled={isSearching || ucasId.length < 10}
                        >
                            {isSearching ? 'Searching...' : 'Search'}
                        </button>
                    </div>
                    <p className={styles.hint}>
                        This is the reference number on your UCAS correspondence.
                    </p>
                </div>

                <button 
                    className={styles.skipBtn}
                    onClick={onSkipLookup}
                >
                    I don't have it — enter details manually
                </button>
            </div>
        );
    }

    // Details confirmation (found existing record)
    if (mode === 'confirm') {
        return (
            <div className={styles.container}>
                <h2 className={styles.title}>Record found</h2>
                <p className={styles.subtitle}>
                    We found your details on our system. Please confirm they are correct:
                </p>

                <form onSubmit={handleSubmit} className={styles.form}>
                    <div className={styles.field}>
                        <label className={styles.label}>Full name</label>
                        <input
                            type="text"
                            value={formData.fullName}
                            onChange={(e) => handleFormChange('fullName', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Date of birth</label>
                        <input
                            type="date"
                            value={formData.dob}
                            onChange={(e) => handleFormChange('dob', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Email address</label>
                        <input
                            type="email"
                            value={formData.email}
                            onChange={(e) => handleFormChange('email', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Mobile number</label>
                        <input
                            type="tel"
                            value={formData.mobile}
                            onChange={(e) => handleFormChange('mobile', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <button type="submit" className={styles.submitBtn}>
                        Confirm and send email
                    </button>
                </form>
            </div>
        );
    }

    // New record (no match found)
    if (mode === 'new') {
        return (
            <div className={styles.container}>
                <h2 className={styles.title}>Enter your details</h2>
                <p className={styles.subtitle}>
                    We'll use these to create your Clearing Enquiry and send confirmation.
                </p>

                <form onSubmit={handleSubmit} className={styles.form}>
                    <div className={styles.field}>
                        <label className={styles.label}>Full name (as on UCAS application)</label>
                        <input
                            type="text"
                            value={formData.fullName}
                            onChange={(e) => handleFormChange('fullName', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Date of birth</label>
                        <input
                            type="date"
                            value={formData.dob}
                            onChange={(e) => handleFormChange('dob', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Email address</label>
                        <input
                            type="email"
                            value={formData.email}
                            onChange={(e) => handleFormChange('email', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <div className={styles.field}>
                        <label className={styles.label}>Mobile number</label>
                        <input
                            type="tel"
                            value={formData.mobile}
                            onChange={(e) => handleFormChange('mobile', e.target.value)}
                            className={styles.input}
                            required
                        />
                    </div>

                    <button type="submit" className={styles.submitBtn}>
                        Submit and send confirmation
                    </button>
                </form>
            </div>
        );
    }

    // Completion screen
    if (mode === 'complete') {
        return (
            <div className={styles.container}>
                <div className={styles.successIcon}>✓</div>
                <h2 className={styles.title}>Confirmation sent</h2>
                
                <div className={styles.confirmBox}>
                    <p><strong>Enquiry reference:</strong> {enquiryResult?.enquiryId}</p>
                    <p><strong>Confirmation sent to:</strong> {enquiryResult?.details?.email}</p>
                </div>

                <div className={styles.nextSteps}>
                    <h3>Next steps</h3>
                    <p>
                        To secure your place, apply through your <strong>UCAS Hub</strong> as soon as possible.
                    </p>
                    <ul>
                        <li><strong>Institution code:</strong> P60</li>
                        <li><strong>Course code:</strong> {courseCode}</li>
                    </ul>
                    <p className={styles.warning}>
                        Courses can fill up quickly during Clearing — please don't delay!
                    </p>
                </div>

                <button className={styles.submitBtn} onClick={onComplete}>
                    Go to UCAS Hub
                </button>
            </div>
        );
    }

    return null;
};

export default DetailsCapture;
