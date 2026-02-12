import React from 'react';
import styles from './TileSelector.module.css';

/**
 * TileSelector
 * A large touch-friendly button selection component.
 * Ref: Projects/Digital Offer Making/prototypes/reference/01_SingleSelectRadio.md
 */
export const TileSelector = ({ options, value, onChange }) => {
    return (
        <div className={styles.container}>
            {options.map((option) => (
                <button
                    key={option.value}
                    className={`${styles.tile} ${value === option.value ? styles.selected : ''}`}
                    onClick={() => onChange(option.value)}
                >
                    {option.label}
                </button>
            ))}
        </div>
    );
};
