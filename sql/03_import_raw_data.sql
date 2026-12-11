-- Akoma Fitness Studio: raw booking import
-- Generated from data/class_bookings.csv
-- Records found: 95

BEGIN;

INSERT INTO import_booking_raw (
    batch_id,
    source_file,
    source_row_number,
    raw_data
)
VALUES
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                1,
                '{"booking_id": "1", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-03 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                2,
                '{"booking_id": "2", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-03 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                3,
                '{"booking_id": "3", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-03 07:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                4,
                '{"booking_id": "4", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-03 07:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                5,
                '{"booking_id": "5", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-03 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                6,
                '{"booking_id": "6", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                7,
                '{"booking_id": "7", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                8,
                '{"booking_id": "8", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                9,
                '{"booking_id": "9", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                10,
                '{"booking_id": "10", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                11,
                '{"booking_id": "11", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                12,
                '{"booking_id": "12", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                13,
                '{"booking_id": "13", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                14,
                '{"booking_id": "14", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                15,
                '{"booking_id": "15", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                16,
                '{"booking_id": "16", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                17,
                '{"booking_id": "17", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                18,
                '{"booking_id": "18", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                19,
                '{"booking_id": "19", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-05 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                20,
                '{"booking_id": "20", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-06 07:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                21,
                '{"booking_id": "21", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-06 07:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                22,
                '{"booking_id": "22", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-06 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                23,
                '{"booking_id": "23", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-06 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                24,
                '{"booking_id": "24", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-06 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                25,
                '{"booking_id": "25", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-10 12:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                26,
                '{"booking_id": "26", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-10 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                27,
                '{"booking_id": "27", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-10 12:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                28,
                '{"booking_id": "28", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-10 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                29,
                '{"booking_id": "29", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-10 12:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                30,
                '{"booking_id": "30", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-11 18:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                31,
                '{"booking_id": "31", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-11 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                32,
                '{"booking_id": "32", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-12 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                33,
                '{"booking_id": "33", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-12 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                34,
                '{"booking_id": "34", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-13 12:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                35,
                '{"booking_id": "35", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-13 12:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                36,
                '{"booking_id": "36", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-13 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                37,
                '{"booking_id": "37", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-13 12:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                38,
                '{"booking_id": "38", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-13 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                39,
                '{"booking_id": "39", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-14 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                40,
                '{"booking_id": "40", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-14 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                41,
                '{"booking_id": "41", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-14 18:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                42,
                '{"booking_id": "42", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-14 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                43,
                '{"booking_id": "43", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-14 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                44,
                '{"booking_id": "44", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-17 18:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                45,
                '{"booking_id": "45", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-17 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                46,
                '{"booking_id": "46", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-17 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                47,
                '{"booking_id": "47", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-17 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                48,
                '{"booking_id": "48", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-17 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                49,
                '{"booking_id": "49", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-18 07:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                50,
                '{"booking_id": "50", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-18 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                51,
                '{"booking_id": "51", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-18 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                52,
                '{"booking_id": "52", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "HIIT", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-18 07:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                53,
                '{"booking_id": "53", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-19 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                54,
                '{"booking_id": "54", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-19 12:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                55,
                '{"booking_id": "55", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-19 12:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                56,
                '{"booking_id": "56", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-19 12:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                57,
                '{"booking_id": "57", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-20 18:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                58,
                '{"booking_id": "58", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-20 18:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                59,
                '{"booking_id": "59", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-20 18:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                60,
                '{"booking_id": "60", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-20 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                61,
                '{"booking_id": "61", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-21 07:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                62,
                '{"booking_id": "62", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-21 07:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                63,
                '{"booking_id": "63", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-21 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                64,
                '{"booking_id": "64", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                65,
                '{"booking_id": "65", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                66,
                '{"booking_id": "66", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                67,
                '{"booking_id": "67", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                68,
                '{"booking_id": "68", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                69,
                '{"booking_id": "69", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-24 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                70,
                '{"booking_id": "70", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                71,
                '{"booking_id": "71", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                72,
                '{"booking_id": "72", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                73,
                '{"booking_id": "73", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                74,
                '{"booking_id": "74", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                75,
                '{"booking_id": "75", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-02-25 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                76,
                '{"booking_id": "76", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-26 18:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                77,
                '{"booking_id": "77", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-26 18:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                78,
                '{"booking_id": "78", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Spin", "trainer": "Daniel K.", "class_capacity": "10", "class_datetime": "2025-02-26 18:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                79,
                '{"booking_id": "79", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-27 07:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                80,
                '{"booking_id": "80", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-27 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                81,
                '{"booking_id": "81", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-27 07:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                82,
                '{"booking_id": "82", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-27 07:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                83,
                '{"booking_id": "83", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-27 07:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                84,
                '{"booking_id": "84", "member_name": "Kojo Anane", "member_email": "kojo.a@example.com", "member_phone": "0201110002", "current_plan": "PAY_AS_YOU_GO", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-01-20 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                85,
                '{"booking_id": "85", "member_name": "Abena Osei", "member_email": "abena.o@example.com", "member_phone": "0209990003", "current_plan": "MONTHLY", "class_name": "Yoga", "trainer": "Comfort A.", "class_capacity": "12", "class_datetime": "2025-01-20 07:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                86,
                '{"booking_id": "86", "member_name": "Akosua Mensah", "member_email": "akosua.m@example.com", "member_phone": "0244000111", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Knee injury, avoid high-impact moves"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                87,
                '{"booking_id": "87", "member_name": "Kwame Owusu", "member_email": "kwame.o@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                88,
                '{"booking_id": "88", "member_name": "Yaa Boateng", "member_email": "yaa.b@example.com", "member_phone": "0209988776", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Training for a 10k in April"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                89,
                '{"booking_id": "89", "member_name": "Kofi Adjei", "member_email": "kofi.a@example.com", "member_phone": "0559911223", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Prefers morning classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                90,
                '{"booking_id": "90", "member_name": "Efua Sarpong", "member_email": "efua.s@example.com", "member_phone": "0246677889", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                91,
                '{"booking_id": "91", "member_name": "Nana Asante", "member_email": "nana.a@example.com", "member_phone": "0277001122", "current_plan": "PAY_AS_YOU_GO", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Pregnant, cleared by doctor for gentle classes"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                92,
                '{"booking_id": "92", "member_name": "Ama Darko", "member_email": "ama.d@example.com", "member_phone": "0244332211", "current_plan": "MONTHLY", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": ""}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                93,
                '{"booking_id": "93", "member_name": "Yaw Antwi", "member_email": "yaw.a@example.com", "member_phone": "0208765432", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Wants to lose 5 kg"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                94,
                '{"booking_id": "94", "member_name": "Esi Quaye", "member_email": "esi.q@example.com", "member_phone": "0244880007", "current_plan": "CLASS_PACK", "class_name": "Strength", "trainer": "Priscilla O.", "class_capacity": "8", "class_datetime": "2025-02-07 12:00", "member_notes": "Asthma, keep inhaler nearby"}'::jsonb
            ),
(
                'AKOMA_INITIAL_IMPORT',
                'class_bookings.csv',
                95,
                '{"booking_id": "95", "member_name": "Kwame Owusu", "member_email": "KWAME.O@example.com", "member_phone": "0201234567", "current_plan": "MONTHLY", "class_name": "Pilates", "trainer": "Comfort A.", "class_capacity": "8", "class_datetime": "2025-02-04 12:00", "member_notes": ""}'::jsonb
            )
ON CONFLICT (batch_id, source_file, source_row_number)
DO NOTHING;


-- Validate staged bookings and quarantine records requiring review.
-- Raw records are retained; this step does not create or modify bookings.

BEGIN;

WITH staged_records AS (
    SELECT
        source_raw_id,
        raw_data,
        COUNT(*) OVER (
            PARTITION BY
                raw_data ->> 'class_name',
                raw_data ->> 'trainer',
                raw_data ->> 'class_datetime'
        ) AS session_booking_count,
        MAX((raw_data ->> 'class_capacity')::INTEGER) OVER (
            PARTITION BY
                raw_data ->> 'class_name',
                raw_data ->> 'trainer',
                raw_data ->> 'class_datetime'
        ) AS session_capacity,
        COUNT(*) OVER (
            PARTITION BY
                LOWER(TRIM(raw_data ->> 'member_email')),
                raw_data ->> 'class_name',
                raw_data ->> 'trainer',
                raw_data ->> 'class_datetime'
        ) AS duplicate_booking_count
    FROM import_booking_raw
    WHERE batch_id = 'AKOMA_INITIAL_IMPORT'
      AND source_file = 'class_bookings.csv'
),
identified_issues AS (
    SELECT
        source_raw_id,
        'SESSION_OVER_CAPACITY' AS issue_code,
        'All bookings for this session require review because the number of staged bookings exceeds the session capacity.' AS issue_description
    FROM staged_records
    WHERE session_booking_count > session_capacity

    UNION ALL

    SELECT
        source_raw_id,
        'DUPLICATE_MEMBER_BOOKING' AS issue_code,
        'A case-insensitive duplicate member email exists for the same class, trainer, and session date and time.' AS issue_description
    FROM staged_records
    WHERE duplicate_booking_count > 1
)
INSERT INTO data_quarantine (
    source_raw_id,
    issue_code,
    issue_description,
    quarantined_at
)
SELECT DISTINCT
    identified_issues.source_raw_id,
    identified_issues.issue_code,
    identified_issues.issue_description,
    CURRENT_TIMESTAMP
FROM identified_issues
WHERE NOT EXISTS (
    SELECT 1
    FROM data_quarantine existing
    WHERE existing.source_raw_id = identified_issues.source_raw_id
      AND existing.issue_code = identified_issues.issue_code
);

COMMIT;

