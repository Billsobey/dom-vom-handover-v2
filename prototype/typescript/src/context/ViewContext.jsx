import React, { createContext, useContext, useState } from 'react';

const ViewContext = createContext();

export function ViewProvider({ children }) {
  const [viewMode, setViewMode] = useState('DOM'); // 'DOM' or 'VOM'

  const toggleViewMode = () => {
    setViewMode(prev => prev === 'DOM' ? 'VOM' : 'DOM');
  };

  return (
    <ViewContext.Provider value={{ viewMode, setViewMode, toggleViewMode }}>
      {children}
    </ViewContext.Provider>
  );
}

export function useView() {
  const context = useContext(ViewContext);
  if (!context) {
    throw new Error('useView must be used within a ViewProvider');
  }
  return context;
}
