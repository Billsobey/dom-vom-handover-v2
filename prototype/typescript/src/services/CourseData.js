/**
 * CourseData.js
 * Loads and normalises course data from Lowest_Tariff_Link.json
 *
 * Provides:
 * - getCourse(code): Get course by UCAS code
 * - getCrosssellOptions(code): Get cross-sell alternatives
 * - checkUpSell(foundationCode, tariff): Check if student qualifies for full course
 */

import lowestTariffData from '../data/Lowest_Tariff_Link.json';

// Parse tariff points from entry requirements text
function parseTariff(entryReqs) {
  if (!entryReqs) return null;

  // Look for "A Level: XX points", "A Levels: XX points", or "A-Level: XX points" pattern
  const aLevelMatch = entryReqs.match(/A[\s-]?Levels?:\s*(\d+)\s*points/i);
  if (aLevelMatch) {
    return parseInt(aLevelMatch[1], 10);
  }

  return null;
}

// Determine if course is a foundation year course
function isFoundationCourse(courseName) {
  if (!courseName) return false;
  return (
    /foundation\s*year/i.test(courseName) ||
    /with\s*(integrated\s+)?foundation/i.test(courseName)
  );
}

// Extract the base course name from a foundation course
function getBaseCourseFromFoundation(courseName) {
  if (!courseName) return null;
  // Remove "with Foundation Year", "with Foundation", or "with Integrated Foundation" suffix
  return courseName.replace(/\s*with\s+(integrated\s+)?foundation\s*(year)?\s*/i, "").trim();
}

// Normalise course data from JSON format
function normaliseCourse(rawCourse) {
  const info = rawCourse.courseInfo;
  const courseName = info["COURSE NAME"] || "";
  const courseCode = info["Course Code"] || "";

  // Parse cross-sell options (filter out NA and empty)
  const crossSellOptions = [
    info["Cross sell option 1"],
    info["Cross sell option 2"],
    info["Cross sell option 3"],
  ].filter(
    (opt) => opt && opt.trim() !== "" && opt.trim().toUpperCase() !== "NA",
  );

  // Determine script type
  const scriptType = info["Which script?"] || "";
  let routeType = "REFER";
  if (scriptType.toUpperCase() === "GREEN") routeType = "VERBAL_OFFER";
  else if (scriptType.toUpperCase() === "BLUE") routeType = "PORTFOLIO";
  else if (scriptType.toUpperCase() === "RED") routeType = "INTERVIEW";

  return {
    code: courseCode,
    name: courseName,
    isOpen: info["Course open?"]?.toUpperCase() === "YES",
    verbalOfferAllowed: info["Verbal offer?"]?.toUpperCase() === "YES",
    scriptType: scriptType,
    routeType: routeType,
    gcseRequirements: info["GCSE requirements"] || null,
    tariffPoints: parseTariff(info["Entry requirements 2025"]),
    entryRequirements: info["Entry requirements 2025"] || "",
    isFoundation: isFoundationCourse(courseName),
    crossSellOptions: crossSellOptions,
    deferralsAccepted:
      info["Deferrals for 2026 accepted?"]?.toUpperCase() === "YES",
    academicCallRequired:
      info["Academic to speak to all students that meet"]?.includes("YES"),
    sheet: rawCourse.sheet,
    isPriority: rawCourse.isPriority,
  };
}

// Build normalised course index
const courseIndex = new Map();
const coursesByName = new Map();

lowestTariffData.forEach((raw) => {
  const course = normaliseCourse(raw);
  if (course.code) {
    courseIndex.set(course.code.toUpperCase(), course);
  }
  if (course.name) {
    coursesByName.set(course.name.toLowerCase().trim(), course);
  }
});

// Also include test courses from Scenarios.js so checkUpSell can "see" them
import { COURSES as MOCK_COURSES, TARIFF_TABLE as MOCK_TARIFFS } from '../data/Scenarios';
MOCK_COURSES.forEach(mock => {
  if (!courseIndex.has(mock.code.toUpperCase())) {
    const normalised = {
      code: mock.code,
      name: mock.name,
      isOpen: true,
      verbalOfferAllowed: !mock.isHealth,
      scriptType: mock.isHealth ? 'RED' : 'GREEN',
      routeType: mock.isHealth ? 'INTERVIEW' : 'VERBAL_OFFER',
      gcseRequirements: null,
      tariffPoints: MOCK_TARIFFS[mock.code] || 100,
      entryRequirements: `Typical offer: ${MOCK_TARIFFS[mock.code] || 100} points`,
      isFoundation: isFoundationCourse(mock.name),
      crossSellOptions: [],
      deferralsAccepted: true,
      academicCallRequired: false
    };
    courseIndex.set(mock.code.toUpperCase(), normalised);
    coursesByName.set(mock.name.toLowerCase().trim(), normalised);
  }
});

export const CourseData = {
  /**
   * Get course by UCAS code
   * @param {string} code - UCAS course code
   * @returns {Object|null} - Normalised course data
   */
  getCourse: (code) => {
    if (!code) return null;
    return courseIndex.get(code.toUpperCase()) || null;
  },

  /**
   * Get course by name
   * @param {string} name - Course name
   * @returns {Object|null} - Normalised course data
   */
  getCourseByName: (name) => {
    if (!name) return null;
    return coursesByName.get(name.toLowerCase().trim()) || null;
  },

  /**
   * Get all courses
   * @returns {Array} - All normalised courses
   */
  getAllCourses: () => {
    return Array.from(courseIndex.values());
  },

  /**
   * Get cross-sell options for a course
   * @param {string} code - UCAS course code
   * @returns {Array} - Resolved course objects for cross-sell
   */
  getCrossSellOptions: (code) => {
    const course = CourseData.getCourse(code);
    if (!course || !course.crossSellOptions?.length) return [];

    // Try to resolve cross-sell names to course objects
    return course.crossSellOptions.map((optName) => {
      const resolved = coursesByName.get(optName.toLowerCase().trim());
      return resolved || { name: optName, code: null, tariffPoints: null };
    });
  },

  /**
   * Check if student applying for foundation qualifies for full course (up-sell)
   * @param {string} foundationCode - Foundation course code
   * @param {number} studentTariff - Student's tariff points
   * @returns {Object|null} - Full course if up-sell opportunity exists
   */
  checkUpSell: (foundationCode, studentTariff) => {
    const foundationCourse = CourseData.getCourse(foundationCode);
    if (!foundationCourse || !foundationCourse.isFoundation) return null;

    // Find the equivalent full course by matching base name
    const baseName = getBaseCourseFromFoundation(foundationCourse.name);
    if (!baseName) return null;

    // Search for a course that matches the base name without "foundation"
    for (const [name, course] of coursesByName) {
      if (
        !course.isFoundation &&
        name.includes(baseName.toLowerCase()) &&
        course.tariffPoints &&
        studentTariff >= course.tariffPoints
      ) {
        return course;
      }
    }

    return null;
  },

  /**
   * Get total course count
   */
  getCourseCount: () => courseIndex.size,
};

export default CourseData;
