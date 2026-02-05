# ~/.zsh/sh/disk_info.zsh

function dinfo() {
    echo "--- Storage Health & Partition Summary ---"
    # Header: Reordered as requested
    # DEVICE(8) MODEL(15) SIZE(6) FS(12) MOUNT/INFO(20) STATUS(8) LIFE(6) TEMP(6)
    printf "% -8s % -15s % -6s % -12s % -20s % -8s % -6s % -6s\n" "DEVICE" "MODEL" "SIZE" "FS" "MOUNT/INFO" "STATUS" "LIFE" "TEMP"
    echo "----------------------------------------------------------------------------------------------------"

    # Iterate over physical disks
    lsblk -dno NAME -e7,1 | while read name; do
        local dev="/dev/$name"
        
        # Basic Info
        local model=$(lsblk -dn -o MODEL "$dev")
        local size=$(lsblk -dn -o SIZE "$dev" | xargs)
        
        # SMART Data
        local smart_a=$(sudo smartctl -A "$dev" 2>/dev/null)
        local smart_h=$(sudo smartctl -H "$dev" 2>/dev/null)
        local smart_i=$(sudo smartctl -i "$dev" 2>/dev/null)

        # --- Temperature ---
        local temp=""
        if [[ "$smart_i" == *"NVMe"* || "$smart_i" == *"NVM Express"* ]]; then
             temp=$(echo "$smart_a" | grep "Temperature:" | awk '{print $2}' | tr -d ' C')
        else
             temp=$(echo "$smart_a" | grep -E "^194 |^190 " | awk '{print $10}' | head -n1)
        fi
        [[ -n "$temp" && "$temp" =~ ^[0-9]+$ ]] && temp="${temp}°C" || temp="--"

        # --- Life ---
        local life="--"
        if [[ "$smart_a" == *"Percentage Used"* ]]; then
             life="$(echo "$smart_a" | grep "Percentage Used" | awk '{print $3}' | tr -d '%')%"
        elif echo "$smart_a" | grep -q "^233 "; then
             life="$(echo "$smart_a" | grep "^233 " | awk '{print $4}')%"
        fi

        # --- Status ---
        local status_text="Unknown"
        local color="\e[33m" 
        if [[ "$smart_h" == *"PASSED"* || "$smart_h" == *"OK"* ]]; then
            status_text="Good"; color="\e[32m"
        fi
        if echo "$smart_h" | grep -q "FAILED"; then
            status_text="Bad"; color="\e[31m"
        fi

        # --- Partition & FS & Mount Info ---
        local fs_types=$(lsblk -nlo FSTYPE "$dev" | grep -v "^$" | sort -u | xargs | sed 's/ /,/g')
        [[ -z "$fs_types" ]] && fs_types="--"

        local mount_info=""
        local mount_list=$(lsblk -nlo MOUNTPOINTS "$dev" | grep -v "^$")
        local labels=$(lsblk -nlo LABEL "$dev" | grep -v "^$" | xargs | sed 's/ /,/g')

        if [[ -n "$mount_list" ]]; then
            if echo "$mount_list" | grep -qx "/" >/dev/null;
            then
                mount_info="root (/)"
            else
                mount_info=$(echo "$mount_list" | xargs | sed 's/ /,/g')
            fi
        elif [[ -n "$labels" ]]; then
            mount_info="(Not Mounted)"
        else
            mount_info="--"
        fi

        local reset="\e[0m"

        # Output: Order changed to: DEVICE MODEL SIZE FS MOUNT/INFO STATUS LIFE TEMP
        printf "% -8s % -15s % -6s % -12s % -20s %b%-8s%b % -6s % -6s\n" \
            "$name" "${model:0:15}" "$size" "${fs_types:0:12}" "${mount_info:0:20}" "$color" "$status_text" "$reset" "$life" "$temp"
    done
}