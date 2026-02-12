import React from 'react';
import { useView } from '../context/ViewContext';
import styles from './Header.module.css';

import logo from '../assets/uoplogo_navy.svg';

export default function Header() {
  const { viewMode, setViewMode } = useView();

  return (
    <header className={styles.header}>
      {/* Top Bar: University Branding */}
      <div className={styles.brandBar}>
        <img src={logo} alt="University of Plymouth" style={{ height: '40px', width: 'auto' }} />
      </div>

      {/* Sub Bar: Application Context & Toggle */}
      <div className={styles.controlsBar}>
        <h1 className={styles.title}>
            Clearing 2026
        </h1>

        <div className={styles.controls}>
            <button 
                type="button"
                onClick={() => setViewMode('DOM')}
                className={`${styles.viewBtn} ${viewMode === 'DOM' ? styles.activeDOM : ''}`}
            >
                Student View (DOM)
            </button>
            
            <button 
                type="button"
                onClick={() => setViewMode('VOM')}
                className={`${styles.viewBtn} ${viewMode === 'VOM' ? styles.activeVOM : ''}`}
            >
                Agent View (VOM)
            </button>
        </div>
      </div>
    </header>
  );
}
