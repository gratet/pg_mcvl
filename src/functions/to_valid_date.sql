


CREATE OR REPLACE FUNCTION mcvl.to_valid_date(date_text TEXT)
RETURNS DATE AS $$

/*
  This function converts a text string to a date. It's designed to handle various date formats and irregularities commonly found in the database. 
  When standard date conversion fails (YYYYMMDD format for 8 characters, or YYYYMM for 6 characters), the function defaults to using the year with January 1st as the date.
  This is particularly useful for handling 'weird' dates in the data, such as:
  - '19331313' interpreted as '1933-01-01' (13th month doesn't exist)
  - '19381308' interpreted as '1938-01-01' (invalid day)
  - '19830229' interpreted as '1983-01-01' (1983 is not a leap year)
  - '19001501' interpreted as '1900-01-01' (15th month doesn't exist)
  - '19511504' interpreted as '1951-01-01' (invalid day)
  - '19890230' interpreted as '1989-01-01' (February 30th doesn't exist)
  
  TODO: need to know the reasons for these 'weird' dates and decide the best approach for handling them in postgres.
*/

DECLARE
    result DATE;
BEGIN

    -- Check for all zeros
    IF date_text = '00000000' OR date_text = '000000' THEN
        RETURN NULL;
    END IF;

    -- Try to convert the date as is for 8 characters
    IF LENGTH(date_text) = 8 THEN
        BEGIN
            -- Check for '00' in the day part and replace with '01'
            IF SUBSTRING(date_text FROM 7 FOR 2) = '00' THEN
                result := TO_DATE(LEFT(date_text, 6) || '01', 'YYYYMMDD');
            ELSE
                result := TO_DATE(date_text, 'YYYYMMDD');
            END IF;
        EXCEPTION WHEN others THEN
            result := NULL;
        END;
    ELSIF LENGTH(date_text) = 6 THEN
        -- If the date has 6 characters, append '01' for the day
        BEGIN
            result := TO_DATE(date_text || '01', 'YYYYMMDD');
        EXCEPTION WHEN others THEN
            result := NULL;
        END;
    ELSE
        -- Use only the year part for other cases
        BEGIN
            result := TO_DATE(LEFT(date_text, 4) || '0101', 'YYYYMMDD');
        EXCEPTION WHEN others THEN
            result := NULL;
        END;
    END IF;
    RETURN result;
END;
$$ LANGUAGE plpgsql;
