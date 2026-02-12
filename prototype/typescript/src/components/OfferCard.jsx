import React from 'react';
import styles from './OfferCard.module.css';

/**
 * OfferCard
 * Displays the result of eligibility checking.
 * Handles all outcome types from MockSalesforce.makeDecision()
 */
export const OfferCard = ({ 
    status, 
    courseName, 
    courseCode,
    gcseRequirements,
    crossSellOptions,
    upSellCourse,
    message
}) => {
    const isOffer = status === 'VERBAL_OFFER_MADE' || status === 'DIGITAL_OFFER';
    const isInterview = status === 'INTERVIEW_NEEDED' || status === 'INTERVIEW_REQUIRED';
    const isBorderline = status === 'NON_VERBAL_OFFER' || status === 'REFERENCE_HOLD';
    const isPortfolio = status === 'PORTFOLIO_NEEDED';
    const isRefer = status === 'REFER_ADMISSIONS';
    const isCourseClosed = status === 'COURSE_CLOSED';
    const isUpSell = status === 'UPSELL_OPPORTUNITY';

    // Determine header text
    let heroTitle = 'Update on your enquiry';
    if (isOffer) heroTitle = 'Great news!';
    if (isUpSell) heroTitle = 'Even better news!';
    if (isCourseClosed) heroTitle = 'Course update';

    return (
        <div className={styles.card}>
            <div className={styles.hero}>
                <h2 className={styles.heroTitle}>{heroTitle}</h2>
            </div>

            <div className={styles.content}>
                {/* Digital Offer (for student view) */}
                {isOffer && (
                    <>
                        <h3 className={styles.headline}>
                            You have been made a <strong>Digital Offer</strong> for <strong>{courseName}</strong>.
                        </h3>
                        <p className={styles.subtext}>
                            Please log in to your UCAS Hub to add this choice.
                            <br/><strong>Institution:</strong> P60
                            <br/><strong>Course:</strong> {courseCode}
                        </p>
                        {gcseRequirements && (
                            <div className={styles.infoBox}>
                                <p><strong>GCSE requirements:</strong> {gcseRequirements}</p>
                            </div>
                        )}
                        <div className={styles.complianceBox}>
                            <p className={styles.complianceText}>
                                <strong>Important:</strong> Courses can become full very quickly in Clearing and, in fairness to others, we cannot give you a formal decision until we have received your application from UCAS. In Clearing you can only apply for one course at a time via UCAS. Without the UCAS application, your application to the University of Plymouth will not progress beyond this point.
                            </p>
                        </div>
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Go to UCAS Hub</button>
                        </div>
                    </>
                )}

                {/* Interview Required (RED script) */}
                {isInterview && (
                    <>
                        <h3 className={styles.headline}>
                            You meet our academic criteria for <strong>{courseName}</strong>.
                            The next step is a short interview.
                        </h3>
                        <p className={styles.subtext}>
                            Health courses require a professional values interview. We will contact you shortly to arrange this.
                        </p>
                        {gcseRequirements && (
                            <div className={styles.infoBox}>
                                <p><strong>GCSE requirements:</strong> {gcseRequirements}</p>
                            </div>
                        )}
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Wait for Contact</button>
                        </div>
                    </>
                )}

                {/* Portfolio Needed (BLUE script) */}
                {isPortfolio && (
                    <>
                        <h3 className={styles.headline}>
                            Your qualifications look promising for <strong>{courseName}</strong>.
                        </h3>
                        <p className={styles.subtext}>
                            This course requires a portfolio review. Please prepare your portfolio and we will be in touch to arrange submission.
                        </p>
                        {gcseRequirements && (
                            <div className={styles.infoBox}>
                                <p><strong>GCSE requirements:</strong> {gcseRequirements}</p>
                            </div>
                        )}
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Portfolio Guidelines</button>
                        </div>
                    </>
                )}

                {/* Borderline / Near Miss */}
                {isBorderline && (
                    <>
                        <h3 className={styles.headline}>
                            We need to review your application further.
                        </h3>
                        <p className={styles.subtext}>
                            Your qualifications are very close to our requirements. An Admissions Tutor will review your details and contact you.
                        </p>
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Request Callback</button>
                        </div>
                    </>
                )}

                {/* Refer to Admissions */}
                {isRefer && (
                    <>
                        <h3 className={styles.headline}>
                            Your enquiry needs specialist review.
                        </h3>
                        <p className={styles.subtext}>
                            {message || 'Our Admissions team will review your application and contact you directly.'}
                        </p>
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Contact Admissions</button>
                        </div>
                    </>
                )}

                {/* Course Closed */}
                {isCourseClosed && (
                    <>
                        <h3 className={styles.headline}>
                            Unfortunately, <strong>{courseName}</strong> is now full for this year.
                        </h3>
                        <p className={styles.subtext}>
                            However, we have similar courses that may interest you:
                        </p>
                        {crossSellOptions && crossSellOptions.length > 0 && (
                            <div className={styles.alternativesList}>
                                {crossSellOptions.map((course, idx) => (
                                    <div key={idx} className={styles.alternativeItem}>
                                        <strong>{course.name}</strong>
                                        {course.code && <span> ({course.code})</span>}
                                        {course.tariffPoints && <span> - {course.tariffPoints} pts</span>}
                                    </div>
                                ))}
                            </div>
                        )}
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Explore Alternatives</button>
                        </div>
                    </>
                )}

                {/* Up-sell Opportunity (Foundation to Full) */}
                {isUpSell && upSellCourse && (
                    <>
                        <h3 className={styles.headline}>
                            Your qualifications exceed the requirements for the foundation year.
                        </h3>
                        <p className={styles.subtext}>
                            You may be eligible for direct entry to <strong>{upSellCourse.name}</strong> instead.
                        </p>
                        <div className={styles.infoBox}>
                            <p><strong>Direct entry course:</strong> {upSellCourse.name} ({upSellCourse.code})</p>
                            <p><strong>Entry requirement:</strong> {upSellCourse.tariffPoints} points</p>
                        </div>
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>Apply for Direct Entry</button>
                            <button className={styles.secondaryBtn}>Keep Foundation Year</button>
                        </div>
                    </>
                )}

                {/* Rejection */}
                {status === 'REJECT' && (
                    <>
                        <h3 className={styles.headline}>
                            Unfortunately, we cannot make you an offer for {courseName} at this time.
                        </h3>
                        <p className={styles.subtext}>
                            However, we may have other courses that suit your profile.
                        </p>
                        {crossSellOptions && crossSellOptions.length > 0 && (
                            <div className={styles.alternativesList}>
                                {crossSellOptions.map((course, idx) => (
                                    <div key={idx} className={styles.alternativeItem}>
                                        <strong>{course.name}</strong>
                                        {course.code && <span> ({course.code})</span>}
                                    </div>
                                ))}
                            </div>
                        )}
                        <div className={styles.actions}>
                            <button className={styles.primaryBtn}>See Foundation Options</button>
                        </div>
                    </>
                )}
            </div>
        </div>
    );
};
