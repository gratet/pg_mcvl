#!/bin/bash

source /project/src/functions/get_elapsed_time.sh

# Initialize variables
DATA_PATH="/data/mcvl"
DATASET=()
DATATABLE=""

# Function to show usage
usage() {
    echo "Usage: $0 --dataset|-ds year1 year2 ... --datatable|-dt [data_type]"
    echo "Data tables: person, enrollment, contribution_1_12, contribution_13, pension, cohabitating or tax_data"
    exit 1
}

# Parse named parameters
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --dataset|-ds)
            shift
            while [[ "$#" -gt 0 ]] && [[ "$1" != --* ]]; do
                DATASET+=("$1")
                shift
            done
            ;;
        --datatable|-dt)
            DATATABLE="$2"
            shift 2
            ;;
        *)
            usage
            ;;
    esac
done

# Check if required arguments are provided
if [ ${#DATASET[@]} -eq 0 ] || [ -z "$DATATABLE" ]; then
    usage
fi

# Main loop to process files
for YEAR in "${DATASET[@]}"; do
    echo "Importing $DATATABLE data for year $YEAR..."

    # Select the appropriate SQL script based on the year and data table
    SQL_SCRIPT_PATH="/project/src/import/"
    FILE_PATTERN=""

    if [ "$DATATABLE" == "person" ]; then
        if [ "$YEAR" -ge 2005 ]; then
            SQL_SCRIPT_PATH+="1-load-persons-2005-2022.sql"
        else
            SQL_SCRIPT_PATH+="1-load-persons-2004.sql"
        fi
        FILE_PATTERN="*$YEAR*PERSONAL*.*"
    elif [ "$DATATABLE" == "enrollment" ]; then
        if [ "$YEAR" -ge 2021 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2021-2022.sql"
        elif [ "$YEAR" -ge 2013 ] && [ "$YEAR" -lt 2021 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2013-2020.sql"
        elif [ "$YEAR" -ge 2010 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2010-2012.sql"
        elif [ "$YEAR" -ge 2010 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2010-2012.sql"
        elif [ "$YEAR" -eq 2009 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2009.sql"
        elif [ "$YEAR" -eq 2008 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2008.sql"    
        elif [ "$YEAR" -ge 2005 ] && [ "$YEAR" -lt 2008 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2005-2007.sql"
        elif [ "$YEAR" -eq 2004 ]; then
            SQL_SCRIPT_PATH+="2-load-enrollments-2004.sql"
        fi
        FILE_PATTERN="*$YEAR*AFILIAD*.*"
    elif [ "$DATATABLE" == "contribution_1_9" ]; then
        if [ "$YEAR" -ge 2013 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2013-2022.sql"
        elif [ "$YEAR" -ge 2005 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2005-2012.sql"
        elif [ "$YEAR" -eq 2004 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2004.sql"
        fi
        FILE_PATTERN="*$YEAR*COTIZA[1-9]_CDF.*"
        
    elif [ "$DATATABLE" == "contribution_10_12" ]; then
        if [ "$YEAR" -ge 2013 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2013-2022.sql"
        elif [ "$YEAR" -ge 2005 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2005-2012.sql"
        elif [ "$YEAR" -lt 2005 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_1_12-2004.sql"
        fi
        FILE_PATTERN="*$YEAR*COTIZA1[0-2]_CDF.*"
    elif [ "$DATATABLE" == "contribution_13" ]; then
        if [ "$YEAR" -ge 2013 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_13-2013-2022.sql"
        elif [ "$YEAR" -ge 2005 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_13-2009-2012.sql"
        elif [ "$YEAR" -lt 2005 ]; then
            SQL_SCRIPT_PATH+="3-load-contributions_13-2004-2008.sql"
        fi
        FILE_PATTERN="*$YEAR*COTIZA13_CDF.*"
    elif [ "$DATATABLE" == "pension" ]; then
        if [ "$YEAR" -ge 2021 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2021-2022.sql"
        elif [ "$YEAR" -ge 2017 ] && [ "$YEAR" -lt 2021 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2017-2020.sql"
        elif [ "$YEAR" -eq 2016 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2016.sql"
        elif [ "$YEAR" -ge 2013 ] && [ "$YEAR" -lt 2016 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2013-2015.sql"
        elif [ "$YEAR" -ge 2009 ] && [ "$YEAR" -lt 2013 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2009-2012.sql"
        elif [ "$YEAR" -ge 2007 ] && [ "$YEAR" -lt 2009 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2007-2008.sql"
        elif [ "$YEAR" -eq 2006 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2006.sql"
        elif [ "$YEAR" -eq 2005 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2005.sql"
        elif [ "$YEAR" -eq 2004 ]; then
            SQL_SCRIPT_PATH+="4-load-pensions-2004.sql"
        fi
        FILE_PATTERN="*$YEAR*PRESTAC*.*"
    elif [ "$DATATABLE" == "cohabitating" ]; then
        SQL_SCRIPT_PATH+="5-load-cohabitating-2005-2022.sql"
        FILE_PATTERN="*$YEAR*CONVIVIR*.*"
    elif [ "$DATATABLE" == "tax_data" ]; then
        if [ "$YEAR" -ge 2017 ] && [ "$YEAR" -lt 2023 ]; then
            SQL_SCRIPT_PATH+="6-load-tax_data-2017-2022.sql"
        elif [ "$YEAR" -eq 2016 ]; then
            SQL_SCRIPT_PATH+="6-load-tax_data-2016.sql"
        elif [ "$YEAR" -eq 2015 ]; then
            SQL_SCRIPT_PATH+="6-load-tax_data-2015.sql"
        elif [ "$YEAR" -ge 2006 ] && [ "$YEAR" -lt 2015 ]; then
            SQL_SCRIPT_PATH+="6-load-tax_data-2006-2014.sql"
        fi
        FILE_PATTERN="*$YEAR*FISCAL*.*"
    fi
    

    # Process each file that matches the pattern
    for FILE in $DATA_PATH/$FILE_PATTERN; do
        [ -e "$FILE" ] || continue  # Skip if no files are found
        echo "Processing file: $FILE"
        
        START_TIME=$(date)
        
        # Execute SQL script and check for errors
        if ! cat $SQL_SCRIPT_PATH | sed "s|:file_path|'$FILE'|g" | sed "s|:year|$YEAR|g" | psql -h localhost -p 5432 -U user -d mcvl; then
            echo "Error processing file: $FILE"
            # Handle the error as required (e.g., exit the script or continue with the next file)
        fi
        
        END_TIME=$(date)

	ELAPSED_TIME=$(get_elapsed_time "$START_TIME" "$END_TIME")
        echo "File $FILE processed in $ELAPSED_TIME (hh:mm:ss)."
        
    done
    
    # Function to update indexes for each table
    update_indexes() {
        local table=$1
        local update_function=$2
        echo "Updating indexes for the $table table..."
        if ! psql -h localhost -p 5432 -U user -d mcvl -c "SELECT $update_function;"; then
            echo "Error updating indexes for the $table table."
            # Handle the error as required
        else
            echo "Indexes for the $table table updated successfully."
        fi
    }


    # Update indexes after all data for the table has been imported
    case $DATATABLE in
        person)
            update_indexes "person" "mcvl.update_indexes_for_person('mcvl$YEAR')"
            ;;
        enrollment)
            update_indexes "enrollment" "mcvl.update_indexes_for_enrollment('mcvl$YEAR')"
            ;;
        #contribution_1_9 | contribution_10_12 | contribution_13)
        contribution_13) # Only do this one time
            update_indexes "contribution" "mcvl.update_indexes_for_contribution('mcvl$YEAR')"
            ;;
        pension)
            update_indexes "pension" "mcvl.update_indexes_for_pension('mcvl$YEAR')"
            ;;
        cohabitating)
            update_indexes "cohabitating" "mcvl.update_indexes_for_cohabitating('mcvl$YEAR')"
            ;;
        tax_data)
            update_indexes "tax_data" "mcvl.update_indexes_for_tax_data('mcvl$YEAR')"
            ;;
    esac

    echo "Data for year $YEAR imported."
done



echo "All data imports for $DATATABLE executed. Revise the log for possible errors while importing."

