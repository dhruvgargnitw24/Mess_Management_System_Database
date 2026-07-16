-- 1. FUNCTION for No. of students in a mess
CREATE OR REPLACE FUNCTION count_students_in_mess(mid INT)
RETURN INT
IS
    total INT;
BEGIN
    SELECT COUNT(*) INTO total
    FROM STUDENT
    WHERE Mess_id = mid;
    RETURN total;
END;
/

SELECT count_students_in_mess(1) FROM DUAL;

-- 2. Procedure: Add Daily Menu Item
CREATE OR REPLACE PROCEDURE AddDailyMenuItem (
    messid INT,
    day_name VARCHAR2,
    itemid INT,
    dish VARCHAR2,
    category VARCHAR2,
    mealtype VARCHAR2
)
IS
BEGIN
    INSERT INTO DAILY_MENU (Mess_id, Day, ItemId, DishName, Category, MealType)
    VALUES (messid, day_name, itemid, dish, category, mealtype);
END;
/

EXEC AddDailyMenuItem(1, 'Wednesday', 101, 'Paneer', 'Vegetarian', 'Lunch');
select * from daily_menu;

-- 3. Trigger: Ensure ratings are within valid range
CREATE OR REPLACE TRIGGER check_rating_before_insert
BEFORE INSERT ON FEEDBACK
FOR EACH ROW
BEGIN
    IF :NEW.Rating < 1 OR :NEW.Rating > 5 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Rating must be between 1 and 5');
    END IF;
END;
/

INSERT INTO FEEDBACK VALUES (6, '23CSB0B01', 1, 6, 'Too salty');

-- 4. Procedure: Get best-rated mess
CREATE OR REPLACE PROCEDURE GetBestRatedMess
IS
    c_result SYS_REFCURSOR;
BEGIN
    OPEN c_result FOR
        SELECT M.id, M.Name, ROUND(AVG(F.Rating), 2) AS Avg_Rating
        FROM MESS M
        JOIN FEEDBACK F ON M.id = F.Mess_id
        GROUP BY M.id, M.Name
        HAVING AVG(F.Rating) = (
            SELECT MAX(AVG(Rating))
            FROM FEEDBACK
            GROUP BY Mess_id
        );
    DBMS_SQL.RETURN_RESULT(c_result);
END;
/

EXEC GetBestRatedMess;

-- 5. Trigger: Prevent inserting workers without rule
CREATE OR REPLACE TRIGGER check_worker_role
BEFORE INSERT ON WORKERS
FOR EACH ROW
BEGIN
    IF :NEW.Role IS NULL OR TRIM(:NEW.Role) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Worker role cannot be empty.');
    END IF;
END;
/

INSERT INTO WORKERS VALUES (18, 'Naveen', '', '123400000', '123400000', 3);

-- 6. Procedure: vendor-total-earnings
CREATE OR REPLACE FUNCTION vendor_total_earnings(vendor_id INT)
RETURN DECIMAL
IS
    total DECIMAL(10,2);
BEGIN
    SELECT NVL(SUM(p.Amount), 0)
    INTO total
    FROM PAYMENT p
    WHERE p.Vendor_id = vendor_id;
    
    RETURN total;
END;
/

SELECT vendor_total_earnings(101) FROM DUAL; 

-- 7. Procedure - last_contract_day
CREATE OR REPLACE FUNCTION get_last_contract_day(mess_id INT)
RETURN DATE
IS
    last_day DATE;
BEGIN
    SELECT DueDate
    INTO last_day
    FROM MESS
    WHERE id = mess_id;

    RETURN last_day;
END;
/

SELECT get_last_contract_day(2) FROM DUAL;