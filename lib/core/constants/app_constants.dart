// Must match the items.category check in supabase/schema.sql.
const categories = ['Textbooks', 'Uniforms', 'Lab gowns', 'Calculators', 'Drafting tools', 'Others'];
const years = ['1st year', '2nd year', '3rd year', '4th year'];
const conditions = ['New', 'Like new', 'Good', 'Fair'];
const meetSpots = ['Library entrance', 'Main gate', 'Canteen', 'Student lounge'];

const simulateReplies = true;

// Only these two for now. Used by the sign-up, post item and home dropdowns;
// stored as plain text in profiles.course and items.course.
const courses = ['BSCS', 'BSIT'];

// TODO(pasa): Placeholder list. Replace with the school's real campus list.
// Used by the sign-up dropdown; stored as plain text in profiles.campus.
const campuses = ['Main campus'];
