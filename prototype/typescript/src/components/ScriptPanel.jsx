import React from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import styles from './ScriptPanel.module.css';

export default function ScriptPanel({ content, children }) {
  if (!content) return null;

  return (
    <div className={styles.panel}>
      <div className={styles.label}>
        <span className="material-icons text-sm">record_voice_over</span>
        Call Handler Script
      </div>
      <div className={styles.content}>
        <ReactMarkdown remarkPlugins={[remarkGfm]}>
          {content}
        </ReactMarkdown>
        {children && <div className="mt-4 border-t border-blue-200 pt-3">{children}</div>}
      </div>
    </div>
  );
}
