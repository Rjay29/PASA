// Must match the items.category check in supabase/schema.sql.
const categories = ['Textbooks', 'Uniforms', 'Lab gowns', 'Calculators', 'Drafting tools', 'Others'];
const years = ['1st year', '2nd year', '3rd year', '4th year'];
const conditions = ['New', 'Like new', 'Good', 'Fair'];
const meetSpots = ['Library entrance', 'Main gate', 'Canteen', 'Student lounge'];

const simulateReplies = true;

// A person's course, picked at sign-up and used by the home filter.
// Stored as plain text in profiles.course.
const courses = ['BSCS', 'BSIT', 'Other'];

// An item can be for everyone. Stored as plain text in items.course.
const allCourses = 'All courses';
const itemCourses = [allCourses, ...courses];

// TODO(pasa): Placeholder list. Replace with the school's real campus list.
// Used by the sign-up dropdown; stored as plain text in profiles.campus.
const campuses = ['Main campus'];
