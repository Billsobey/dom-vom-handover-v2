import React, { useState } from 'react';
import { TileSelector } from './components/TileSelector';
import { OfferCard } from './components/OfferCard';
import { MockSalesforce } from './services/MockSalesforce';
import { CourseData } from './services/CourseData';
import { COURSES } from './data/Scenarios';
import styles from './App.module.css';
import { ViewProvider, useView } from './context/ViewContext';
import Header from './components/Header';
import ScriptPanel from './components/ScriptPanel';
import { VOM_SCRIPTS, STATUS_SCRIPTS } from './data/VOMScript';
import { TariffHelper } from './components/TariffHelper';
import { DetailsCapture } from './components/DetailsCapture';

/**
 * Main Application Logic
 * Manages the multi-step state machine.
 */
function AppContent() {
  const { viewMode } = useView();

  const formatScript = (template, variables) => {
    if (!template) return null;
    let script = template;
    for (const [key, value] of Object.entries(variables)) {
      script = script.replace(new RegExp(`{{${key}}}`, 'g'), value || 'Unknown');
    }
    return script;
  };

  // Steps: TRIAGE_RESIDENCY | TRIAGE_MAIN | INTERNATIONAL_EXIT | WITHDRAWAL_INFO | CHANGE_COURSE_INFO | ACCOMMODATION_INFO | DEFERRAL_INFO | ID_CHECK | FOUND | PG_EXIT | LEVEL_SELECT | COURSE_SELECT | PHARMACY_EXIT | MEDICINE_EXIT | GRADE_INPUT | RESULT | UCAS_LOOKUP | DETAILS_CAPTURE | OFFER_COMPLETE
  const [step, setStep] = useState('TRIAGE_RESIDENCY');
  const [formData, setFormData] = useState({
    level: '', // 'UG' or 'PG'
    courseCode: '',
    grades: '', // Changed from 0 to empty string for cleaner input
    studentId: '',
    residency: '' // 'UK' or 'INTL'
  });
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [applicantStatus, setApplicantStatus] = useState(null);
  
  // Post-offer data capture state
  const [captureMode, setCaptureMode] = useState('lookup'); // 'lookup' | 'confirm' | 'new' | 'complete'
  const [prefillData, setPrefillData] = useState(null);
  const [ucasIdEntered, setUcasIdEntered] = useState('');
  const [enquiryResult, setEnquiryResult] = useState(null);

  // --- Handlers ---

  const handleResidency = (value) => {
    setFormData(prev => ({ ...prev, residency: value }));
    if (value === 'INTL') {
      setStep('INTERNATIONAL_EXIT');
    } else {
      setStep('TRIAGE_MAIN');
    }
  };

  const handleTriageMain = (value) => {
    if (value === 'APPLY') {
      setStep('LEVEL_SELECT');
    } else if (value === 'STATUS') {
      setStep('ID_CHECK');
    } else if (value === 'WITHDRAW') {
      setStep('WITHDRAWAL_INFO');
    } else if (value === 'CHANGE') {
      setStep('CHANGE_COURSE_INFO');
    } else if (value === 'ACCOMMODATION') {
      setStep('ACCOMMODATION_INFO');
    } else if (value === 'DEFERRAL') {
      setStep('DEFERRAL_INFO');
    }
  };

  const handleIdCheck = async () => {
    setLoading(true);
    const response = await MockSalesforce.checkApplicant(formData.studentId);
    setLoading(false);

    if (response.status === 'FOUND') {
      setApplicantStatus(response.data);
      setStep('FOUND');
    } else {
      alert('Record not found. Proceeding as new enquiry.');
      setStep('LEVEL_SELECT');
    }
  };

  const handleLevelSelect = (level) => {
    setFormData(prev => ({ ...prev, level }));
    if (level === 'PG') {
      setStep('PG_EXIT');
    } else {
      setStep('COURSE_SELECT');
    }
  };

  const handleCourseSelect = (code) => {
    setFormData(prev => ({ ...prev, courseCode: code }));

    // Check for exclusions immediately
    if (code === 'M102') {
      setStep('PHARMACY_EXIT');
    } else if (['A100', 'A206'].includes(code)) {
      setStep('MEDICINE_EXIT');
    }
  };

  const handleCalculate = async () => {
    setLoading(true);

    const decision = await MockSalesforce.makeDecision(
      formData.courseCode,
      Number(formData.grades) || 0 // Ensure valid number
    );

    // Normalize service output. Older stubs returned `course`; newer ones return `courseCode`.
    const selectedCourse = COURSES.find(c => c.code === formData.courseCode);
    const courseCode = decision.courseCode || decision.course || formData.courseCode;
    const courseName = decision.courseName || selectedCourse?.name;

    setResult({
      ...decision,
      courseCode,
      courseName
    });
    setLoading(false);
    setStep('RESULT');
  };
  // --- Render Steps ---

  const renderResidency = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.TRIAGE_RESIDENCY} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Welcome to Plymouth Clearing</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Where do you normally live?</h1>
        <TileSelector
          options={[
            { label: 'United Kingdom', value: 'UK' },
            { label: 'International (Outside UK)', value: 'INTL' }
          ]}
          value={formData.residency}
          onChange={handleResidency}
        />
      </div>
    </div>
  );

  const renderTriageMain = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.TRIAGE_MAIN} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>How can we help?</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Select an option below</h1>
        <TileSelector
          options={[
            { label: 'Apply for a course (Clearing)', value: 'APPLY' },
            { label: 'Check my Application', value: 'STATUS' },
            { label: 'Accommodation', value: 'ACCOMMODATION' },
            { label: 'Change my Course', value: 'CHANGE' },
            { label: 'Defer my place', value: 'DEFERRAL' },
            { label: 'Withdraw my Application', value: 'WITHDRAW' }
          ]}
          value={null}
          onChange={handleTriageMain}
        />
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_RESIDENCY')}>Back</button>
        </div>
      </div>
    </div>
  );

  const renderInternationalExit = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.INTERNATIONAL_EXIT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>International Applicants</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact our International Admissions team.</h1>
        <p className={styles.subtext}>
          We cannot process international clearing applications online. Please call us directly.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_RESIDENCY')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call +44 1752 585858</button>
        </div>
      </div>
    </div>
  );

  const renderWithdrawalInfo = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.WITHDRAWAL_INFO} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Withdraw or Release</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Manage your withdrawal via UCAS Hub.</h1>
        <p className={styles.subtext}>
          You do not need to speak to us to withdraw. Please log into your UCAS Hub and select "I no longer wish to go to university" or "Decline my place".
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
          <button className={styles.primaryBtn}>Go to UCAS Hub</button>
        </div>
      </div>
    </div>
  );

  const renderChangeCourseInfo = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.CHANGE_COURSE_INFO} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Change Course</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact Admissions.</h1>
        <p className={styles.subtext}>
          Internal course transfers must be processed by our agents. Please hold while we transfer you.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Admissions</button>
        </div>
      </div>
    </div>
  );

  const renderAccommodationInfo = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.ACCOMMODATION_INFO} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Accommodation</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact our Accommodation team.</h1>
        <p className={styles.subtext}>
          Our Accommodation team can advise on availability, booking windows, and support options.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Accommodation</button>
        </div>
      </div>
    </div>
  );

  const renderDeferralInfo = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.DEFERRAL_INFO} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Deferrals</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact Admissions.</h1>
        <p className={styles.subtext}>
          Deferrals must be reviewed by our Admissions team.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Admissions</button>
        </div>
      </div>
    </div>
  );

  const renderIdCheck = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.ID_CHECK} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Check your status</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Enter your Student or UCAS Number</h1>

        <input
          type="text"
          className={styles.inputBig}
          value={formData.studentId}
          placeholder="e.g. 2026001"
          onChange={(e) => setFormData(p => ({ ...p, studentId: e.target.value }))}
        />

        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
          <button className={styles.primaryBtn} onClick={handleIdCheck} disabled={loading}>
            {loading ? 'Checking...' : 'Find my Application'}
          </button>
        </div>
      </div>
    </div>
  );

  const renderFound = () => {
    // ... logic for title/message
    const status = applicantStatus?.currentStatus;
    let title = `Welcome back, ${applicantStatus?.name}`;
    let message = "We found your application.";
    let subtext = "Please check your UCAS Hub for the latest decision.";
    let action = "Go to UCAS Hub";
    let showAdmissionsContact = false;
    
    // Script Selection Logic
    let currentScript = VOM_SCRIPTS.FOUND; // Default

    if (status === 'U/F') currentScript = STATUS_SCRIPTS.U_F;
    else if (status === 'U/I') currentScript = STATUS_SCRIPTS.U_I;
    else if (status === 'C/F') currentScript = STATUS_SCRIPTS.C_F;
    else if (status === 'C/I') currentScript = STATUS_SCRIPTS.C_I;
    else if (status === 'R_ALERT') currentScript = STATUS_SCRIPTS.R_ALERT;
    else if (status === 'R') currentScript = STATUS_SCRIPTS.R;
    else if (status === 'W') currentScript = STATUS_SCRIPTS.W;
    else if (status === 'D' || status === 'C/D' || status === 'U/D') currentScript = STATUS_SCRIPTS.D;
    else if (status === '_/_') currentScript = STATUS_SCRIPTS.NO_DECISION;
    else if (status === '_/F' || status === '_/I') currentScript = STATUS_SCRIPTS.WAITING;
    else if (status === 'U/_' || status === 'C/_') currentScript = STATUS_SCRIPTS.ACTION_REQUIRED;

    if (status === 'U/F' || status === 'U/I') {
      title = status === 'U/F' ? "Congratulations!" : "Insurance Choice";
      message = status === 'U/F' ? "Your place is confirmed." : "You currently hold an insurance offer with us.";
      subtext = status === 'U/F'
        ? "We are delighted to accept you. Please check UCAS Hub for your confirmation letter."
        : "If your Firm choice has not confirmed you, contact them first. If you want Plymouth and there are vacancies, you may need to self-release in UCAS Hub.";
    } else if (status === 'C/F') {
      title = "Place Pending";
      message = "We are waiting for your results.";
      subtext = "If you have met your conditions, your status will update shortly. If you have missed your conditions, please check UCAS Hub first.";
      action = "Check UCAS Hub";
    } else if (status === 'R_ALERT') {
      title = "Update on your application";
      message = "We are unable to confirm your place.";
      subtext = "Please read the feedback on your UCAS Hub carefully. If you want formal feedback, you can request it by email.";
    } else if (status === 'C/I') {
      title = "Insurance Choice";
      message = "Please contact your Firm choice.";
      subtext = "You are currently holding an insurance offer with us. You must be released by your Firm choice before we can confirm you.";
    } else if (status === '_/_') {
      title = "Application Received";
      message = "We have received your application.";
      subtext = "A decision has not yet been made. Please keep checking your UCAS Hub for updates.";
    } else if (status === 'U/_' || status === 'C/_') {
      title = "Action Required";
      message = "An update is waiting for your response.";
      subtext = "You may have an alternative offer or a direct application that needs confirmation. Please check UCAS Hub or contact Admissions by email.";
    } else if (status === 'R') {
      title = "Application Outcome";
      message = "Your application was not successful in the cycle.";
      subtext = "You may be able to reapply through UCAS Clearing if there are vacancies.";
    } else if (status === 'W' || status === 'D' || status === 'C/D' || status === 'U/D') {
      title = "Application Update";
      message = "Your application was withdrawn or declined.";
      subtext = "You can reapply through UCAS Clearing if you wish to pursue a place.";
    }

    const formattedScript = formatScript(currentScript, {
      COURSE: applicantStatus?.prior_interest,
      REASON: applicantStatus?.alertReason
    });

    return (
      <div className={styles.card}>
        {viewMode === 'VOM' && <ScriptPanel content={formattedScript} />}
        <div className={styles.hero} style={{ backgroundColor: '#0066CC' }}>
          <h2 className={styles.heroTitle}>{title}</h2>
        </div>
        <div className={styles.content}>
          <h1 className={styles.question}>{message}</h1>

          <div className={styles.statusBox}>
            <p><strong>Status:</strong> {status}</p>
            <p><strong>Course:</strong> {CourseData.getCourse(applicantStatus?.prior_interest)?.name || 'Unknown'}</p>
            <p><strong>Course code:</strong> {applicantStatus?.prior_interest}</p>
          </div>

          <p className={styles.subtext}>{subtext}</p>

          <div className={styles.nav}>
            <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
            <button className={styles.primaryBtn}>{action}</button>
            {showAdmissionsContact && (
              <button className={styles.secondaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Admissions</button>
            )}
          </div>
        </div>
      </div>
    );
  };

  const renderPgExit = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.PG_EXIT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Postgraduate Enquiries</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact Admissions directly.</h1>
        <p className={styles.subtext}>
          Digital Clearing is currently for Undergraduate courses only.
          <br /><br />
          For Postgraduate applications (MSc, MA, PGCE), please call our admissions team.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('LEVEL_SELECT')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Admissions</button>
        </div>
      </div>
    </div>
  );

  const renderPharmacyExit = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.PHARMACY_EXIT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Pharmacy Applicants</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact University of Bath.</h1>
        <p className={styles.subtext}>
          We do not process Pharmacy applications directly. They are handled by our partner, the University of Bath.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('COURSE_SELECT')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Redirecting to Bath...')}>Visit Bath Website</button>
        </div>
      </div>
    </div>
  );

  const renderMedicineExit = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.MEDICINE_EXIT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Course Not Available Online</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Please contact Admissions.</h1>
        <p className={styles.subtext}>
          Applications for this course cannot be processed online.
        </p>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('COURSE_SELECT')}>Back</button>
          <button className={styles.primaryBtn} onClick={() => alert('Call +44 1752 585858')}>Call Admissions</button>
        </div>
      </div>
    </div>
  );


  const renderLevelSelect = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.LEVEL_SELECT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Start a course in 2026</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Which level of study are you interested in?</h1>
        <TileSelector
          options={[
            { label: 'Undergraduate', value: 'UG' },
            { label: 'Postgraduate', value: 'PG' }
          ]}
          value={formData.level}
          onChange={handleLevelSelect}
        />
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('TRIAGE_MAIN')}>Back</button>
        </div>
      </div>
    </div>
  );

  const renderCourseSelect = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && <ScriptPanel content={VOM_SCRIPTS.COURSE_SELECT} />}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Start a course in 2026</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Choose your course of interest</h1>
        <select
          className={styles.dropdown}
          value={formData.courseCode}
          onChange={(e) => handleCourseSelect(e.target.value)}
        >
          <option value="">Select a course...</option>
          <option value="V100">BA (Hons) History</option>
          <option value="C800">BSc (Hons) Psychology</option>
          <option value="C801">BSc (Hons) Psychology with Foundation</option>
          <option value="B741">BSc (Hons) Adult Nursing</option>
          <option value="M102">MPharm (Hons) Pharmacy</option>
          <option value="A100">BMBS Medicine</option>
          <option value="A206">BDS Dental Surgery</option>
        </select>
        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('LEVEL_SELECT')}>Back</button>
          <button
            className={styles.primaryBtn}
            onClick={() => {
              if (['M102', 'A100', 'A206'].includes(formData.courseCode)) return;
              setStep('GRADE_INPUT');
            }}
            disabled={!formData.courseCode || ['M102', 'A100', 'A206'].includes(formData.courseCode)}
          >
            Next
          </button>
        </div>
      </div>
    </div>
  );

  const renderGradeInput = () => (
    <div className={styles.card}>
      {viewMode === 'VOM' && (
        <ScriptPanel content={VOM_SCRIPTS.GRADE_INPUT}>
          <TariffHelper />
        </ScriptPanel>
      )}
      <div className={styles.hero}>
        <h2 className={styles.heroTitle}>Start a course in 2026</h2>
      </div>
      <div className={styles.content}>
        <h1 className={styles.question}>Enter your tariff points</h1>
        <p className={styles.helper}>Enter your known or expected UCAS tariff points. (e.g., 104, 120)</p>

        <input
          type="number"
          className={styles.inputBig}
          value={formData.grades}
          onChange={(e) => setFormData(p => ({ ...p, grades: e.target.value ? parseInt(e.target.value) : '' }))}
        />
        
        <div className="mt-4 text-center">
            <a 
              href="https://www.ucas.com/applying/before-you-apply/what-and-where-to-study/entry-requirements/calculate-your-ucas-tariff-points" 
              target="_blank" 
              rel="noopener noreferrer"
              className={styles.link}
            >
              Don't know your points? Calculate them on UCAS.com
            </a>
        </div>

        <div className={styles.nav}>
          <button className={styles.navBtn} onClick={() => setStep('COURSE_SELECT')}>Back</button>
          <button className={styles.primaryBtn} onClick={handleCalculate} disabled={loading}>
            {loading ? 'Checking...' : 'Check Eligibility'}
          </button>
        </div>
      </div>
    </div>
  );

  const renderResult = () => {
    let script = null;
    if (viewMode === 'VOM') {
      // Map outcome to appropriate VOM script
      switch (result.outcome) {
        case 'VERBAL_OFFER_MADE':
        case 'DIGITAL_OFFER':
          script = VOM_SCRIPTS.offer_met;
          break;
        case 'INTERVIEW_NEEDED':
        case 'INTERVIEW_REQUIRED':
          script = VOM_SCRIPTS.offer_interview;
          break;
        case 'PORTFOLIO_NEEDED':
          script = VOM_SCRIPTS.offer_portfolio;
          break;
        case 'NON_VERBAL_OFFER':
        case 'REFERENCE_HOLD':
          script = VOM_SCRIPTS.offer_non_verbal;
          break;
        case 'COURSE_CLOSED':
          script = VOM_SCRIPTS.offer_course_closed;
          break;
        case 'UPSELL_OPPORTUNITY':
          script = VOM_SCRIPTS.offer_upsell;
          break;
        case 'REFER_ADMISSIONS':
          script = VOM_SCRIPTS.offer_refer;
          break;
        case 'REJECT':
        default:
          script = VOM_SCRIPTS.offer_reject;
          break;
      }
    }

    // Build cross-sell option strings for script placeholders
    const crossSellOption1 = result.crossSellOptions?.[0] 
      ? `${result.crossSellOptions[0].name} (${result.crossSellOptions[0].code})` 
      : '';
    const crossSellOption2 = result.crossSellOptions?.[1] 
      ? `${result.crossSellOptions[1].name} (${result.crossSellOptions[1].code})` 
      : '';
    const crossSellOption3 = result.crossSellOptions?.[2] 
      ? `${result.crossSellOptions[2].name} (${result.crossSellOptions[2].code})` 
      : '';

    const formattedScript = formatScript(script, {
      COURSE_CODE: result.courseCode,
      COURSE_NAME: result.courseName,
      CROSS_SELL_OPTION_1: crossSellOption1,
      CROSS_SELL_OPTION_2: crossSellOption2,
      CROSS_SELL_OPTION_3: crossSellOption3,
      UPSELL_COURSE_NAME: result.upSellCourse?.name || '',
      UPSELL_COURSE_CODE: result.upSellCourse?.code || '',
      CONTACT_PHONE: result.contactPhone || 'the number you provided',
      CONTACT_EMAIL: result.contactEmail || 'the email you provided'
    });

    return (
      <div className="flex flex-col gap-6 w-full max-w-4xl mx-auto">
        {viewMode === 'VOM' && <ScriptPanel content={formattedScript} />}
        <OfferCard 
          status={result.outcome} 
          courseName={result.courseName} 
          courseCode={result.courseCode}
          gcseRequirements={result.gcseRequirements}
          crossSellOptions={result.crossSellOptions}
          upSellCourse={result.upSellCourse}
          message={result.message}
        />
        <div style={{ textAlign: 'center', marginTop: '20px' }}>
          {/* Show Continue button for positive outcomes, Start Over for others */}
          {['VERBAL_OFFER_MADE', 'DIGITAL_OFFER', 'INTERVIEW_NEEDED', 'PORTFOLIO_NEEDED'].includes(result.outcome) ? (
            <button 
              className={styles.primaryBtn} 
              onClick={() => {
                setCaptureMode('lookup');
                setPrefillData(null);
                setEnquiryResult(null);
                setStep('UCAS_LOOKUP');
              }}
            >
              Continue
            </button>
          ) : (
            <button className={styles.navBtn} onClick={() => setStep('TRIAGE_RESIDENCY')}>Start Over</button>
          )}
        </div>
      </div>
    );
  };

  // --- Post-Offer Data Capture ---
  
  const handleLookupComplete = (data, ucasId) => {
    setUcasIdEntered(ucasId);
    if (data) {
      // Found existing record - pre-populate
      setPrefillData({
        fullName: data.fullName,
        dob: data.dob,
        email: data.email,
        mobile: data.mobile
      });
      setCaptureMode('confirm');
    } else {
      // No match - collect fresh
      setPrefillData(null);
      setCaptureMode('new');
    }
    setStep('DETAILS_CAPTURE');
  };

  const handleDetailsSubmit = async (details) => {
    const enquiry = await MockSalesforce.createClearingEnquiry({
      ...details,
      courseCode: result?.courseCode,
      courseName: result?.courseName,
      outcome: result?.outcome
    });
    setEnquiryResult(enquiry);
    setCaptureMode('complete');
    setStep('OFFER_COMPLETE');
  };

  const handleOfferComplete = () => {
    window.open('https://www.ucas.com/dashboard', '_blank');
  };

  // Define post-offer scripts locally to ensure availability
  const POST_OFFER_SCRIPTS = {
    lookup: `
### **OFFER MADE — CAPTURING DETAILS**

> I'm delighted to let you know that you have been made a **Digital Offer** for **{{COURSE_NAME}}**.
> To complete this and send you a confirmation email, do you have your **10-digit UCAS Personal ID** to hand?
> This is the reference number on your UCAS correspondence.
> *[If they have it, enter it now and search]*
> *[If they don't have it, proceed to collect details manually]*
`,
    confirm: `
### **RECORD FOUND — CONFIRMING DETAILS**

> Great news — I've found your record on our system.
> Can I just confirm a few details with you?
> - **Name:** {{FULL_NAME}}
> - **Email:** {{EMAIL}}
> - **Mobile:** {{MOBILE}}
> Is all of that correct? *[Update any changes]*
> Perfect. I'll send your confirmation email to **{{EMAIL}}** now.
`,
    new: `
### **NEW RECORD — COLLECTING DETAILS**

> No problem — I'll just take a few details to set you up on our system.
> Firstly, can I take your **full name** exactly as it appears on your UCAS application?
> And your **date of birth**?
> What is the best **email address** to send your confirmation to?
> And a **mobile number** we can reach you on if needed?
> Thank you. I'm just creating your record now...
`,
    complete: `
### **OFFER COMPLETE — CONFIRMATION SENT**

> That's all done. Your enquiry reference is **{{ENQUIRY_ID}}**.
> I've sent a confirmation email to **{{EMAIL}}** — please read this carefully.
> **Important:** To secure your place, you must now apply through your **UCAS Hub** as soon as possible.
> Our institution code is **P60** and the course code is **{{COURSE_CODE}}**.
> Courses can fill up quickly during Clearing, so please don't delay.
> Is there anything else I can help you with today?
`
  };

  const renderDetailsCapture = () => {
    // Determine VOM script based on capture mode
    let script = null;
    if (viewMode === 'VOM') {
      script = POST_OFFER_SCRIPTS[captureMode];
    }

    // Format script with available data
    const formattedScript = script ? formatScript(script, {
      COURSE_NAME: result?.courseName || 'Unknown',
      COURSE_CODE: result?.courseCode || 'Unknown',
      FULL_NAME: prefillData?.fullName || '',
      EMAIL: prefillData?.email || enquiryResult?.details?.email || '',
      MOBILE: prefillData?.mobile || '',
      ENQUIRY_ID: enquiryResult?.enquiryId || ''
    }) : null;

    return (
      <div className={styles.card}>
        {viewMode === 'VOM' && <ScriptPanel content={formattedScript} />}
        <div className={styles.hero} style={{ backgroundColor: '#0066CC' }}>
          <h2 className={styles.heroTitle}>
            {captureMode === 'complete' ? 'Confirmation sent' : 'Capture details'}
          </h2>
        </div>
        <DetailsCapture
          mode={captureMode}
          courseName={result?.courseName}
          courseCode={result?.courseCode}
          prefillData={prefillData}
          onLookupComplete={handleLookupComplete}
          onDetailsSubmit={handleDetailsSubmit}
          onSkipLookup={() => {
            setCaptureMode('new');
            setStep('DETAILS_CAPTURE');
          }}
          onComplete={handleOfferComplete}
          enquiryResult={enquiryResult}
        />
      </div>
    );
  };

  return (
    <>
      <Header />
      <div className="app-container pt-8 pb-12 px-4">
        {step === 'TRIAGE_RESIDENCY' && renderResidency()}
        {step === 'TRIAGE_MAIN' && renderTriageMain()}
        {step === 'INTERNATIONAL_EXIT' && renderInternationalExit()}
        {step === 'WITHDRAWAL_INFO' && renderWithdrawalInfo()}
        {step === 'CHANGE_COURSE_INFO' && renderChangeCourseInfo()}
        {step === 'ACCOMMODATION_INFO' && renderAccommodationInfo()}
        {step === 'DEFERRAL_INFO' && renderDeferralInfo()}
        {step === 'PHARMACY_EXIT' && renderPharmacyExit()}
        {step === 'MEDICINE_EXIT' && renderMedicineExit()}
        {step === 'ID_CHECK' && renderIdCheck()}
        {step === 'FOUND' && renderFound()}
        {step === 'PG_EXIT' && renderPgExit()}
        {step === 'LEVEL_SELECT' && renderLevelSelect()}
        {step === 'COURSE_SELECT' && renderCourseSelect()}
        {step === 'GRADE_INPUT' && renderGradeInput()}
        {step === 'RESULT' && result && renderResult()}
        {step === 'UCAS_LOOKUP' && renderDetailsCapture()}
        {step === 'DETAILS_CAPTURE' && renderDetailsCapture()}
        {step === 'OFFER_COMPLETE' && renderDetailsCapture()}
      </div>
    </>
  );
}

function App() {
  return (
    <ViewProvider>
      <AppContent />
    </ViewProvider>
  );
}

export default App;
