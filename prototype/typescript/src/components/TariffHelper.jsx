import React, { useState } from 'react';
import styles from './TariffHelper.module.css';

const TARIFF_DATA = {
  'A-Level': { 'A*': 56, 'A': 48, 'B': 40, 'C': 32, 'D': 24, 'E': 16 },
  'BTEC Ext. Diploma': {
    'D*D*D*': 168, 'D*D*D': 160, 'D*DD': 152, 'DDD': 144, 
    'DDM': 128, 'DMM': 112, 'MMM': 96, 'MMP': 80, 'MPP': 64, 'PPP': 48
  }
};

export function TariffHelper() {
  const [isOpen, setIsOpen] = useState(false);
  const [calcItems, setCalcItems] = useState([]);
  const [selectedType, setSelectedType] = useState('A-Level');
  const [selectedGrade, setSelectedGrade] = useState('');

  const toggle = () => setIsOpen(!isOpen);

  const addItem = () => {
    if (!selectedGrade) return;
    const points = TARIFF_DATA[selectedType][selectedGrade];
    setCalcItems([...calcItems, { type: selectedType, grade: selectedGrade, points }]);
    setSelectedGrade('');
  };

  const removeItem = (index) => {
    setCalcItems(calcItems.filter((_, i) => i !== index));
  };

  const totalPoints = calcItems.reduce((sum, item) => sum + item.points, 0);

  if (!isOpen) {
    return (
      <button onClick={toggle} className={styles.triggerBtn}>
        <span className="material-icons" style={{ fontSize: '18px' }}>calculate</span>
        Open Tariff Cheat Sheet
      </button>
    );
  }

  return (
    <div className={styles.container}>
      <div className={styles.header}>
        <h3 className={styles.title}>
          <span className="material-icons">school</span>
          Quick Tariff Calculator
        </h3>
        <button onClick={toggle} className={styles.closeBtn}>
          <span className="material-icons">close</span>
        </button>
      </div>

      {/* Calculator Section */}
      <div className={styles.calculator}>
        <div className={styles.controls}>
          <select 
            className={styles.select}
            value={selectedType}
            onChange={(e) => { setSelectedType(e.target.value); setSelectedGrade(''); }}
          >
            {Object.keys(TARIFF_DATA).map(t => <option key={t} value={t}>{t}</option>)}
          </select>
          <select 
            className={styles.select}
            value={selectedGrade}
            onChange={(e) => setSelectedGrade(e.target.value)}
          >
            <option value="">Select Grade...</option>
            {Object.keys(TARIFF_DATA[selectedType]).map(g => (
              <option key={g} value={g}>{g} ({TARIFF_DATA[selectedType][g]})</option>
            ))}
          </select>
          <button 
            onClick={addItem}
            disabled={!selectedGrade}
            className={styles.addBtn}
          >
            Add
          </button>
        </div>

        {calcItems.length > 0 && (
          <div className={styles.results}>
            <ul className={styles.itemList}>
              {calcItems.map((item, idx) => (
                <li key={idx} className={styles.item}>
                  <span>{item.type} ({item.grade})</span>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <strong>{item.points}</strong>
                    <button onClick={() => removeItem(idx)} className={styles.removeBtn}>×</button>
                  </div>
                </li>
              ))}
            </ul>
            <div className={styles.totalRow}>
              <span>Total Points</span>
              <span>{totalPoints}</span>
            </div>
          </div>
        )}
      </div>

      {/* Reference Tables */}
      <div className={styles.reference}>
        <div className={styles.refColumn}>
          <h4>A-Levels</h4>
          <table className={styles.table}>
            <tbody>
              {Object.entries(TARIFF_DATA['A-Level']).map(([g, p]) => (
                <tr key={g}><td>{g}</td><td><b>{p}</b></td></tr>
              ))}
            </tbody>
          </table>
        </div>
        <div className={styles.refColumn}>
          <h4>BTEC Ext. Diploma</h4>
          <div className={styles.scrollArea}>
            <table className={styles.table}>
              <tbody>
                {Object.entries(TARIFF_DATA['BTEC Ext. Diploma']).map(([g, p]) => (
                  <tr key={g}><td>{g}</td><td><b>{p}</b></td></tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
