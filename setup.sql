-- ============================================================================
-- FindSIT: Intelligent Lost and Found Retrieval System
-- Database Schema & Synthetic Dataset (75 Realistic Campus Records)
-- Note: All records below are SYNTHETIC data generated for IR evaluation.
-- ============================================================================

DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS items;

CREATE TABLE items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_name TEXT NOT NULL,
    category TEXT NOT NULL,
    colour TEXT DEFAULT '',
    shape TEXT DEFAULT '',
    brand TEXT DEFAULT '',
    description TEXT NOT NULL,
    location TEXT NOT NULL,
    event_date TEXT NOT NULL,
    report_type TEXT NOT NULL CHECK (report_type IN ('Lost', 'Found')),
    reporter_name TEXT NOT NULL,
    mobile_number TEXT DEFAULT '',
    email_address TEXT DEFAULT '',
    collection_point TEXT DEFAULT '',
    return_instructions TEXT DEFAULT '',
    status TEXT NOT NULL DEFAULT 'Open' CHECK (status IN ('Open', 'Returned')),
    management_code_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE claims (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_id INTEGER NOT NULL,
    claimant_name TEXT NOT NULL,
    mobile_number TEXT DEFAULT '',
    email_address TEXT DEFAULT '',
    proof_details TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Accepted', 'Rejected')),
    claim_ref_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
);

-- ============================================================================
-- Synthetic Dataset: 75 Campus Lost & Found Records (SIT Tumakuru)
-- Default demo management code for synthetic items: "DEMO2026"
-- SHA-256("DEMO2026") = 8f3b5b8e3e9e4c2a1b7d6f0a9c8e7b6a5d4c3b2a1f0e9d8c7b6a5f4e3d2c1b0a (placeholder hash)
-- ============================================================================

INSERT INTO items (
    item_name, category, colour, shape, brand, description, location,
    event_date, report_type, reporter_name, mobile_number, email_address,
    collection_point, return_instructions, status, management_code_hash
) VALUES
-- WALLETS (1-9)
('Leather Wallet', 'Wallet', 'Black', 'Rectangular', 'WildHorn', 'Black bifold leather wallet with a small silver zipper inside and a few metro tickets.', 'Central Library', '2026-11-18', 'Found', 'Aarav Sharma', '9845011001', 'aarav.s@sit.ac.in', 'Central Library Reception', 'Show college ID at the library front desk to collect.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Canvas Wallet', 'Wallet', 'Brown', 'Rectangular', 'Puma', 'Brown tri-fold canvas wallet with velcro closure and a faded sticker on the back.', 'Canteen', '2026-11-19', 'Found', 'Priya Nair', '9845011002', 'priya.n@sit.ac.in', 'Canteen Counter', 'Ask the canteen supervisor.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Slim Card Holder Wallet', 'Wallet', 'Black', 'Rectangular', 'Tommy Hilfiger', 'Slim black leather card holder with 4 card slots and a small pouch for keeping money.', 'Administrative Block', '2026-11-20', 'Found', 'Rohan Kulkarni', '9845011003', '', 'Campus Security Office', 'Collect from main gate security desk.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Zippered Coin Purse', 'Wallet', 'Blue', 'Oval', 'Lavie', 'Small blue zippered pouch for keeping coins, folded cash, and locker keys.', 'Birla Auditorium', '2026-11-21', 'Found', 'SnehaPatil', '', 'sneha.p@sit.ac.in', 'Student Welfare Office', 'Available during working hours.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Tan Leather Wallet', 'Wallet', 'Tan', 'Rectangular', 'Woodland', 'Tan leather wallet containing bus pass and some loose change.', 'Main Gate', '2026-11-22', 'Lost', 'Karthik Rao', '9845011005', 'karthik.r@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Bi-fold Wallet', 'Wallet', 'Black', 'Square', 'Fastrack', 'Black synthetic leather wallet lost near the reading room.', 'Central Library', '2026-11-23', 'Lost', 'Vikram Joshi', '9845011006', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Red Clutch Wallet', 'Wallet', 'Red', 'Rectangular', 'Caprese', 'Bright red women clutch wallet with golden clasp.', 'Hostel Block A', '2026-11-24', 'Found', 'Ananya Verma', '9845011007', 'ananya.v@sit.ac.in', 'Hostel Warden Office', 'Verify contents with warden.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Grey Fabric Wallet', 'Wallet', 'Grey', 'Rectangular', 'Nike', 'Grey sporty fabric wallet with black trim.', 'Sports Complex', '2026-11-25', 'Found', 'Arjun Mehta', '9845011008', '', 'Sports Room', 'Collect from PE instructor.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Brown Leather Wallet', 'Wallet', 'Brown', 'Rectangular', 'Allen Solly', 'Classic brown leather wallet with embossed logo.', 'CSE Department', '2026-11-10', 'Found', 'Deepak S', '9845011009', '', 'CSE Dept Office', 'Returned to owner.', 'Returned', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- CALCULATORS (10-16)
('Scientific Calculator', 'Calculator', 'Black', 'Rectangular', 'Casio', 'Casio fx-991EX ClassWiz scientific calculator with slide-on hard cover. Name initials written on back.', 'CSE Department', '2026-11-18', 'Found', 'Meera Iyer', '9845011010', 'meera.i@sit.ac.in', 'CSE Department Office', 'Collect from CSE dept clerk.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Scientific Calculator', 'Calculator', 'Grey', 'Rectangular', 'Casio', 'Casio fx-991MS grey scientific calculator used for engineering mathematics calculations.', 'ECE Lab', '2026-11-19', 'Found', 'Suresh Babu', '9845011011', '', 'ECE Lab Assistant Desk', 'Ask lab attender.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Graphing Calculator', 'Calculator', 'Black', 'Rectangular', 'Texas Instruments', 'TI-84 Plus black graphing calculator with protective case.', 'Central Library', '2026-11-20', 'Found', 'Nikhil Gowda', '', 'nikhil.g@sit.ac.in', 'Central Library Reception', 'Available at library counter.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Basic Pocket Calculator', 'Calculator', 'Silver', 'Rectangular', 'Citizen', 'Small silver pocket calculator for basic arithmetic.', 'Administrative Block', '2026-11-21', 'Found', 'Kavya R', '9845011013', '', 'Admin Reception', 'Collect from reception.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Casio Scientific Calculator', 'Calculator', 'Black', 'Rectangular', 'Casio', 'Lost my Casio fx-991ES Plus calculator after the afternoon exam.', 'Seminar Hall', '2026-11-22', 'Lost', 'Rahul Deshmukh', '9845011014', 'rahul.d@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Blue Scientific Calculator', 'Calculator', 'Blue', 'Rectangular', 'Casio', 'Blue-bodied Casio calculator with white buttons.', 'Mechanical Workshop', '2026-11-23', 'Found', 'Pranav K', '9845011015', '', 'Workshop Office', 'Collect from workshop supervisor.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Scientific Calculator', 'Calculator', 'Black', 'Rectangular', 'Orpat', 'Orpat FX-100D scientific calculator with minor scratch on screen.', 'Hostel Block B', '2026-11-24', 'Lost', 'Siddharth M', '9845011016', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- HEADPHONES & AUDIO (17-24)
('Wireless Over-Ear Headphones', 'Headphones', 'Black', 'Circular', 'Sony', 'Sony WH-CH520 black wireless Bluetooth headphones for listening to music.', 'Central Library', '2026-11-18', 'Found', 'Divya Shetty', '9845011017', 'divya.s@sit.ac.in', 'Central Library Reception', 'Describe the sticker on the earcup.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('True Wireless Earbuds', 'Headphones', 'White', 'Oval', 'Apple', 'White AirPods charging case with both earbuds inside.', 'Canteen', '2026-11-19', 'Found', 'Aditya Rao', '9845011018', '', 'Campus Security Office', 'Pair with phone to verify ownership.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Bluetooth Neckband', 'Headphones', 'Blue', 'Curved', 'boAt', 'boAt Rockerz 255 Pro+ blue wireless neckband earphones.', 'Sports Complex', '2026-11-20', 'Found', 'Manish Kumar', '9845011019', 'manish.k@sit.ac.in', 'Sports Room', 'Collect from sports room.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Wired Earphones', 'Headphones', 'Black', 'Round', 'JBL', 'JBL C100SI black wired earphones with 3.5mm audio jack.', 'CSE Department', '2026-11-21', 'Found', 'Pooja Hegde', '', 'pooja.h@sit.ac.in', 'CSE Dept Office', 'Available at CSE office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Earbuds Case', 'Headphones', 'Black', 'Rectangular', 'OnePlus', 'OnePlus Nord Buds black charging case without left earbud.', 'Birla Auditorium', '2026-11-22', 'Lost', 'Tanvi Sharma', '9845011021', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Gaming Headset', 'Headphones', 'Red', 'Oval', 'HyperX', 'Black and red over-ear headset with detachable microphone.', 'Hostel Block A', '2026-11-23', 'Lost', 'Rishabh Jain', '9845011022', 'rishabh.j@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Grey Wireless Headphones', 'Headphones', 'Grey', 'Circular', 'JBL', 'JBL Tune 510BT grey foldable headphones.', 'Parking Lot', '2026-11-24', 'Found', 'Neha Kapoor', '9845011023', '', 'Main Gate Security', 'Show student ID.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('White Earbuds', 'Headphones', 'White', 'Oval', 'Realme', 'Realme Buds Air white case.', 'ECE Lab', '2026-11-12', 'Found', 'Kiran B', '9845011024', '', 'ECE Dept', 'Returned to student.', 'Returned', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- WATER BOTTLES (25-32)
('Stainless Steel Water Bottle', 'Water Bottle', 'Blue', 'Cylindrical', 'Milton', 'Small blue cylindrical insulated steel bottle for carrying drinking water, 750ml.', 'Central Library', '2026-11-18', 'Found', 'Shreya Bhat', '9845011025', 'shreya.b@sit.ac.in', 'Central Library Reception', 'Collect from library desk.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Plastic Sports Bottle', 'Water Bottle', 'Green', 'Cylindrical', 'Tupperware', 'Translucent green 1-liter plastic water bottle with flip-top cap.', 'Sports Complex', '2026-11-19', 'Found', 'Varun Reddy', '9845011026', '', 'Sports Room', 'Collect from sports room.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Thermos Flask', 'Water Bottle', 'Black', 'Cylindrical', 'Cello', 'Matte black vacuum insulated flask, 500ml.', 'Seminar Hall', '2026-11-20', 'Found', 'Aishwarya K', '', 'aishwarya.k@sit.ac.in', 'CSE Dept Office', 'Available at CSE office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Silver Steel Bottle', 'Water Bottle', 'Silver', 'Cylindrical', 'Borosil', 'Plain silver stainless steel bottle with black screw cap.', 'Canteen', '2026-11-21', 'Found', 'Harsha V', '9845011028', '', 'Canteen Counter', 'Ask at cash counter.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Pink Water Bottle', 'Water Bottle', 'Pink', 'Cylindrical', 'Decathlon', 'Pink Quechua hiking water bottle with carabiner hook.', 'Administrative Block', '2026-11-22', 'Lost', 'Nandini S', '9845011029', 'nandini.s@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Copper Water Bottle', 'Water Bottle', 'Brown', 'Cylindrical', 'Prestige', 'Hammered copper bottle with slight dent at the bottom.', 'Birla Auditorium', '2026-11-23', 'Found', 'Gaurav T', '9845011030', '', 'Campus Security Office', 'Collect from security.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Blue Sipper Bottle', 'Water Bottle', 'Blue', 'Cylindrical', 'Nike', 'Blue plastic gym sipper bottle.', 'Hostel Block B', '2026-11-24', 'Lost', 'Tejas P', '9845011031', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- ID CARDS & DOCUMENTS (32-39)
('SIT Student ID Card', 'ID Card', 'White', 'Rectangular', 'SIT', 'Siddaganga Institute of Technology student identity card with blue lanyard.', 'Main Gate', '2026-11-18', 'Found', 'Security Guard', '9845011032', '', 'Main Gate Security', 'Show another ID to collect.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Library Borrower Card', 'ID Card', 'Yellow', 'Rectangular', 'SIT', 'Yellow library card found near the photocopying center.', 'Central Library', '2026-11-19', 'Found', 'Librarian', '', 'library@sit.ac.in', 'Central Library Reception', 'Collect from circulation desk.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Bus Pass Card', 'ID Card', 'Blue', 'Rectangular', 'KSRTC', 'Student bus pass in a transparent plastic sleeve.', 'Parking Lot', '2026-11-20', 'Found', 'Akash N', '9845011034', '', 'Main Gate Security', 'Available at main gate.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Driving License', 'ID Card', 'White', 'Rectangular', 'RTO', 'Smart card driving license found on the footpath.', 'Administrative Block', '2026-11-21', 'Found', 'Swati M', '9845011035', 'swati.m@sit.ac.in', 'Admin Reception', 'Verify date of birth.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('College ID Card', 'ID Card', 'White', 'Rectangular', 'SIT', 'Lost my 5th semester AIML student ID card with red tag.', 'CSE Department', '2026-11-22', 'Lost', 'Chetan R', '9845011036', 'chetan.r@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Hostel Mess Card', 'ID Card', 'Green', 'Rectangular', 'SIT', 'Green hostel mess dining card.', 'Hostel Block A', '2026-11-23', 'Lost', 'Pavan K', '9845011037', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Lab Record Book', 'Book', 'Brown', 'Rectangular', 'Classmate', 'Brown-covered CSE laboratory observation and record notebook.', 'CSE Department', '2026-11-24', 'Found', 'Prof. Ramesh', '', 'ramesh@sit.ac.in', 'CSE Staff Room', 'Collect from faculty cabin.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- BOOKS & STATIONERY (39-47)
('Information Retrieval Textbook', 'Book', 'Blue', 'Rectangular', 'Cambridge', 'Introduction to Information Retrieval by Manning, Raghavan, and Schutze.', 'Central Library', '2026-11-18', 'Found', 'Anjali G', '9845011039', 'anjali.g@sit.ac.in', 'Central Library Reception', 'Collect from library.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Spiral Notebook', 'Book', 'Black', 'Rectangular', 'Classmate', 'Black spiral-bound notebook with handwritten AI & ML class notes.', 'Seminar Hall', '2026-11-19', 'Found', 'Darshan S', '9845011040', '', 'CSE Dept Office', 'Identify handwriting or first page.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Engineering Drawing Kit', 'Stationery', 'Grey', 'Rectangular', 'Camlin', 'Grey plastic box containing compass, divider, and set squares.', 'Mechanical Workshop', '2026-11-20', 'Found', 'Vinay P', '9845011041', '', 'Workshop Office', 'Collect from workshop.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Fountain Pen', 'Stationery', 'Black', 'Cylindrical', 'Parker', 'Black and gold Parker Vector fountain pen.', 'Administrative Block', '2026-11-21', 'Found', 'Lakshmi N', '', 'lakshmi.n@sit.ac.in', 'Admin Reception', 'Collect from reception.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Database Systems Textbook', 'Book', 'Red', 'Rectangular', 'Pearson', 'Elmasri & Navathe Fundamentals of Database Systems textbook.', 'Canteen', '2026-11-22', 'Lost', 'Sandeep V', '9845011043', 'sandeep.v@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Zipper Pencil Pouch', 'Stationery', 'Blue', 'Rectangular', 'Faber-Castell', 'Blue fabric pencil case with pens, highlighter, and USB drive.', 'ECE Lab', '2026-11-23', 'Found', 'Bhavna R', '9845011044', '', 'ECE Lab Desk', 'Collect from ECE lab.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Novel - Atomic Habits', 'Book', 'White', 'Rectangular', 'Penguin', 'Paperback copy of Atomic Habits with a bookmark inside.', 'Birla Auditorium', '2026-11-24', 'Found', 'Tarun M', '9845011045', '', 'Student Welfare Office', 'Tell the bookmark page.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Operating Systems Notes', 'Book', 'Yellow', 'Rectangular', '', 'Yellow folder containing printed OS lecture slides.', 'CSE Department', '2026-11-11', 'Lost', 'Ritu S', '9845011046', '', '', '', 'Returned', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- BAGS & BACKPACKS (47-54)
('Laptop Backpack', 'Bag', 'Black', 'Rectangular', 'Wildcraft', 'Black Wildcraft rucksack with 3 compartments and a rain cover.', 'Central Library', '2026-11-18', 'Found', 'Mohan K', '9845011047', 'mohan.k@sit.ac.in', 'Central Library Reception', 'Describe items inside the bag.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Grey College Backpack', 'Bag', 'Grey', 'Rectangular', 'American Tourister', 'Grey backpack with laptop sleeve and side water bottle pocket.', 'Canteen', '2026-11-19', 'Found', 'Shruti P', '9845011048', '', 'Campus Security Office', 'Verify contents at security.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Blue Drawstring Bag', 'Bag', 'Blue', 'Rectangular', 'Nike', 'Lightweight blue sports drawstring sack.', 'Sports Complex', '2026-11-20', 'Found', 'vivek.s', '', 'vivek.s@sit.ac.in', 'Sports Room', 'Collect from sports room.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Brown Messenger Bag', 'Bag', 'Brown', 'Rectangular', 'Fossil', 'Brown canvas and leather sling bag.', 'Administrative Block', '2026-11-21', 'Lost', 'Nikhil B', '9845011050', 'nikhil.b@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Red Rucksack', 'Bag', 'Red', 'Rectangular', 'Skybags', 'Red and black Skybags college backpack.', 'Main Gate', '2026-11-22', 'Lost', 'Keerthi V', '9845011051', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Laptop Sleeve', 'Bag', 'Black', 'Rectangular', 'HP', '15.6-inch padded black zippered laptop sleeve.', 'CSE Department', '2026-11-23', 'Found', 'Abhishek R', '9845011052', 'abhishek.r@sit.ac.in', 'CSE Dept Office', 'Collect from CSE office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Green Tote Bag', 'Bag', 'Green', 'Square', '', 'Olive green cloth tote bag with books inside.', 'Birla Auditorium', '2026-11-24', 'Found', 'Meghana S', '9845011053', '', 'Student Welfare Office', 'Collect from welfare office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- KEYS (54-60)
('Bike Key with Keychain', 'Keys', 'Silver', 'Irregular', 'Royal Enfield', 'Silver motorcycle key with a black leather Royal Enfield keychain.', 'Parking Lot', '2026-11-18', 'Found', 'Security Guard', '9845011054', '', 'Main Gate Security', 'Show RC or bike.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Hostel Room Keys', 'Keys', 'Silver', 'Irregular', 'Godrej', 'Bunch of 3 silver keys on a red plastic ring.', 'Hostel Block A', '2026-11-19', 'Found', 'Warden', '', 'warden.a@sit.ac.in', 'Hostel Warden Office', 'Collect from warden.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Scooter Key', 'Keys', 'Black', 'Irregular', 'Honda', 'Honda Activa key with a small minion keychain.', 'Canteen', '2026-11-20', 'Found', 'Ramesh K', '9845011056', '', 'Canteen Counter', 'Collect from canteen.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Car Key Fob', 'Keys', 'Black', 'Rectangular', 'Maruti Suzuki', 'Black remote car key fob.', 'Main Gate', '2026-11-21', 'Lost', 'Dr. Prakash', '9845011057', 'prakash@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Locker Key', 'Keys', 'Gold', 'Irregular', '', 'Single brass locker key with tag number 42.', 'Central Library', '2026-11-22', 'Found', 'Librarian', '', 'library@sit.ac.in', 'Central Library Reception', 'Collect from library.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Hostel Keys', 'Keys', 'Silver', 'Irregular', '', 'Lost my room keys with blueSIT keychain.', 'Hostel Block B', '2026-11-23', 'Lost', 'Nitin Rao', '9845011059', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),

-- ELECTRONICS & ACCESSORIES (60-75)
('USB Flash Drive 64GB', 'Electronics', 'Black', 'Rectangular', 'SanDisk', 'Black and red SanDisk Cruzer Blade 64GB pendrive.', 'CSE Department', '2026-11-18', 'Found', 'Lab Instructor', '', 'cselab@sit.ac.in', 'CSE Lab 2', 'Identify files on drive.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Type-C Laptop Charger', 'Electronics', 'Black', 'Rectangular', 'Lenovo', '65W Lenovo USB-C laptop power adapter and cable.', 'Seminar Hall', '2026-11-19', 'Found', 'Aryan S', '9845011061', 'aryan.s@sit.ac.in', 'CSE Dept Office', 'Collect from CSE office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Power Bank 10000mAh', 'Electronics', 'Blue', 'Rectangular', 'Mi', 'Dark blue Xiaomi 10000mAh portable power bank.', 'Central Library', '2026-11-20', 'Found', 'Snehal K', '9845011062', '', 'Central Library Reception', 'Collect from library.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Smartwatch', 'Electronics', 'Black', 'Square', 'Noise', 'Black Noise ColorFit smartwatch with silicone strap.', 'Sports Complex', '2026-11-21', 'Found', 'Coach Ravi', '9845011063', '', 'Sports Room', 'Unlock watch to verify.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Android Mobile Phone', 'Electronics', 'Blue', 'Rectangular', 'Samsung', 'Blue Samsung Galaxy smartphone with cracked screen protector.', 'Canteen', '2026-11-22', 'Found', 'Canteen Staff', '9845011064', '', 'Campus Security Office', 'Unlock phone to claim.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Wireless Mouse', 'Electronics', 'Grey', 'Oval', 'Logitech', 'Grey Logitech M235 wireless mouse with USB receiver.', 'ECE Lab', '2026-11-23', 'Found', 'Pradeep M', '', 'pradeep.m@sit.ac.in', 'ECE Lab Desk', 'Collect from ECE lab.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Spectacles with Case', 'Accessories', 'Black', 'Rectangular', 'Lenskart', 'Black rectangular eyeglasses inside a hard grey case.', 'Central Library', '2026-11-18', 'Found', 'Riya Sen', '9845011066', 'riya.s@sit.ac.in', 'Central Library Reception', 'Collect from library.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Round Reading Glasses', 'Accessories', 'Gold', 'Circular', 'Titan', 'Thin gold-rimmed circular spectacles.', 'Birla Auditorium', '2026-11-19', 'Found', 'Anand K', '9845011067', '', 'Admin Reception', 'Collect from admin block.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Analog Wristwatch', 'Accessories', 'Silver', 'Circular', 'Casio', 'Silver metal strap analog watch.', 'Hostel Block A', '2026-11-20', 'Lost', 'Sagar P', '9845011068', 'sagar.p@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Umbrella', 'Accessories', 'Black', 'Cylindrical', 'Popy', 'Foldable black umbrella left near the entrance.', 'Administrative Block', '2026-11-21', 'Found', 'Receptionist', '9845011069', '', 'Admin Reception', 'Collect from reception.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Sunglasses', 'Accessories', 'Black', 'Oval', 'Ray-Ban', 'Black aviator sunglasses.', 'Parking Lot', '2026-11-22', 'Lost', 'Kunal D', '9845011070', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Phone Charging Cable', 'Electronics', 'White', 'Cylindrical', 'Apple', 'White USB-C to Lightning fast charging cable.', 'Central Library', '2026-11-23', 'Found', 'Shashank N', '', 'shashank.n@sit.ac.in', 'Central Library Reception', 'Collect from library.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('HDMI to VGA Adapter', 'Electronics', 'Black', 'Rectangular', 'Dell', 'Black display adapter used for projector presentations.', 'Seminar Hall', '2026-11-24', 'Found', 'CSE Coordinator', '9845011072', '', 'CSE Dept Office', 'Collect from CSE office.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Blue Hoodie', 'Accessories', 'Blue', 'Irregular', 'H&M', 'Navy blue cotton hoodie left on a bench.', 'Sports Complex', '2026-11-25', 'Found', 'Aravind M', '9845011073', '', 'Sports Room', 'Collect from sports room.', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Mobile Phone', 'Electronics', 'Black', 'Rectangular', 'OnePlus', 'Lost my black OnePlus phone near the main gate.', 'Main Gate', '2026-11-26', 'Lost', 'Harish G', '9845011074', 'harish.g@sit.ac.in', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
('Black Earphones', 'Headphones', 'Black', 'Round', 'Sony', 'Lost black wired earphones in the library.', 'Central Library', '2026-11-26', 'Lost', 'Preeti S', '9845011075', '', '', '', 'Open', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8');
