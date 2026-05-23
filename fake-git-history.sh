#!/bin/bash

# Ensure the repository is up-to-date
git pull origin main

input_year=2016

# Set variables
start_date="$input_year-9-1"  # First date of contributions
end_date="$input_year-12-25"    # Last date of contributions
total_commits=30        # Total commits to generate (adjust to fit your target)
weekend_start_month=2    # After how many months to start committing on weekends (1 = start from February)

# Generate Singapore public holidays for the given year
generate_holidays() {
    local year=$1
    holidays=()

    # New Year's Day (January 1)
    holidays+=("$year-01-01")

    # Chinese New Year (1st and 2nd day of the 1st lunar     month)
    chinese_new_year_1=$(date -d "$year-01-01 + 1 month" "+%Y-%m-%d")  # Approximation for the 1st day
    chinese_new_year_2=$(date -d "$year-01-01 + 2 months" "+%Y-%m-%d")  # Approximation for the 2nd day
    holidays+=("$chinese_new_year_1" "$chinese_new_year_2")

    # Good Friday (Friday before Easter Sunday)
    good_friday=$(date -d "$year-03-21 + 2 days" "+%Y-%m-%d")  # Approximation for Easter
    holidays+=("$good_friday")

    # Labour Day (May 1)
    holidays+=("$year-05-01")

    # Hari Raya Puasa (1st day of Shawwal)
    hari_raya_puasa=$(date -d "$year-05-01 + 1 month" "+%Y-%m-%d")  # Approximation
    holidays+=("$hari_raya_puasa")

    # Hari Raya Haji (10th day of Dhu al-Hijjah)
    hari_raya_haji=$(date -d "$year-06-01 + 5 months" "+%Y-%m-%d")  # Approximation
    holidays+=("$hari_raya_haji")

    # National Day (August 9)
    holidays+=("$year-08-09")

    # Deepavali (15th day of the 7th month in the Hindu lunar calendar)
    deepavali=$(date -d "$year-10-01 + 14 days" "+%Y-%m-%d")  # Approximation for Deepavali
    holidays+=("$deepavali")

    # Christmas Day (December 25)
    holidays+=("$year-12-25")

    # Boxing Day (December 26)
    holidays+=("$year-12-26")
}

# Generate holidays for the given year (2025 in this case)
generate_holidays "$input_year"

# Generate the list of weekdays (Monday - Friday) within the given date range
dates_weekdays=()
dates_weekends=()
current_date="$start_date"

# Loop through dates and collect weekdays and weekends
while [[ "$current_date" < "$end_date" ]]; do
    # Get day of the week (1=Monday, 7=Sunday) and check if it's a weekday (1-5) or weekend (6-7)
    day_of_week=$(date -d "$current_date" +%u 2>/dev/null || echo $(date -j -f "%Y-%m-%d" "$current_date" +%u))

    # Skip holidays
    if [[ ! " ${holidays[@]} " =~ " $current_date " ]]; then
        if [[ "$day_of_week" -lt 6 ]]; then
            # Weekdays
            dates_weekdays+=("$current_date")
        elif [[ "$day_of_week" -gt 5 ]]; then
            # Weekends (Saturday/Sunday)
            dates_weekends+=("$current_date")
        fi
    fi

    # Increment the date by one day
    current_date=$(date -I -d "$current_date + 1 day" 2>/dev/null || echo $(date -j -v+1d -f "%Y-%m-%d" "$current_date" "+%Y-%m-%d"))
done

# Check the number of weekdays and weekends available
total_weekdays=${#dates_weekdays[@]}
total_weekends=${#dates_weekends[@]}

# Print the number of weekdays and weekends available
echo "Number of weekdays available: $total_weekdays"
echo "Number of weekends available: $total_weekends"

# Check if there are enough weekdays for the desired number of commits
if [[ "$total_weekdays" -lt "$total_commits" ]]; then
    echo "Warning: Not enough weekdays in the date range for $total_commits commits."
    exit 1
fi

# Generate commits, alternating between weekdays first and weekends after the specified month
commit_dates=()
current_month=$(date -d "$start_date" +%m)

if [[ "$current_month" -ge "$weekend_start_month" ]]; then
    # After the first two months, include weekends in the commits
    commit_dates=("${dates_weekdays[@]}" "${dates_weekends[@]}")
else
    # First two months, only weekdays
    commit_dates=("${dates_weekdays[@]}")
fi

# Randomly shuffle commit days for the required number of commits
commit_dates=$(shuf -e "${commit_dates[@]}" -n "$total_commits")

# Loop to make commits on those random dates
for date in $commit_dates; do
    # Set the commit date to the randomly selected date (set time to noon)
    commit_date="$date 12:00:00"  # Format: YYYY-MM-DD HH:MM:SS
    export GIT_COMMITTER_DATE="$commit_date"
    export GIT_AUTHOR_DATE="$commit_date"
    
    # Create an empty commit (force add the date)
    git commit --allow-empty -m "Modify files" --date "$commit_date"
done

# Push the changes to the main branch
git push origin main

echo "Fake commits generated and pushed successfully."