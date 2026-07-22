#!/bin/bash

# Let’s keep the same **file-based user manager**, but add:

# * functions
# * signal handling with `trap`
# * file locking
# * syslog logging
# * basic error handling

DATA_DIR="./data"
USER_FILE="$DATA_DIR/users.txt"
LOCK_FILE="$DATA_DIR/users.lock"

# Exit immediately when a command fails
set -e

log_message() {
    local message="$1"

    # Writes to system logs
    logger -t user-manager "$message"
}

cleanup() {
    rm -f "$LOCK_FILE"
    log_message "Program stopped and lock removed"
    echo
    echo "Cleaning up..."
    exit
}

handle_error() {
    local line_number="$1"

    log_message "Error occurred on line $line_number"
    echo "An error occurred on line $line_number."
    cleanup
}

setup() {
    mkdir -p "$DATA_DIR"
    touch "$USER_FILE"
}

acquire_lock() {
    if [ -e "$LOCK_FILE" ]; then
        echo "Another instance is already running."
        exit 1
    fi

    touch "$LOCK_FILE"
}

view_users() {
    if [ ! -s "$USER_FILE" ]; then
        echo "No users found."
        return
    fi

    echo "Users:"
    awk '{print NR ". " $0}' "$USER_FILE"
}

add_user() {
    read -r -p "Enter username: " username

    if [ -z "$username" ]; then
        echo "Username cannot be empty."
        return
    fi

    if grep -qx "$username" "$USER_FILE"; then
        echo "User already exists."
        return
    fi

    echo "$username" >> "$USER_FILE"

    log_message "User added: $username"
    echo "$username added successfully."
}

delete_user() {
    read -r -p "Enter username to delete: " username

    if ! grep -qx "$username" "$USER_FILE"; then
        echo "User not found."
        return
    fi

    sed -i "/^${username}$/d" "$USER_FILE"

    log_message "User deleted: $username"
    echo "$username deleted successfully."
}

show_menu() {
    echo
    echo "================"
    echo " User Manager"
    echo "================"
    echo "1. View users"
    echo "2. Add user"
    echo "3. Delete user"
    echo "4. Exit"
}

main() {
    setup
    acquire_lock

    while true; do
        show_menu
        read -r -p "Choose an option: " option

        case "$option" in
            1)
                view_users
                ;;
            2)
                add_user
                ;;
            3)
                delete_user
                ;;
            4)
                cleanup
                ;;
            *)
                echo "Invalid option."
                ;;
        esac
    done
}

# Handle Ctrl+C and termination signals
trap cleanup SIGINT SIGTERM

# Handle command errors
trap 'handle_error $LINENO' ERR

main


# Run it with:

# ```bash
# chmod +x user-manager.sh
# ./user-manager.sh
# ```

# ## What was added

# ### Functions

# Each task is separated into a function:

# ```bash
# add_user
# delete_user
# view_users
# cleanup
# ```

# This makes the script easier to read and maintain.

# ### Signal handling

# ```bash
# trap cleanup SIGINT SIGTERM
# ```

# When you press `Ctrl+C`, Bash receives `SIGINT`. The script runs `cleanup` before exiting.

# ### File locking

# ```bash
# if [ -e "$LOCK_FILE" ]; then
#     echo "Another instance is already running."
#     exit 1
# fi
# ```

# The lock file prevents two copies of the script from modifying `users.txt` at the same time.

# ### Syslog logging

# ```bash
# logger -t user-manager "User added: $username"
# ```

# This sends messages to the Linux system logs.

# You can check them using:

# ```bash
# journalctl -t user-manager
# ```

# ### Error handling

# ```bash
# set -e
# trap 'handle_error $LINENO' ERR
# ```

# * `set -e` stops the script when a command fails.
# * `ERR` runs `handle_error`.
# * `$LINENO` shows where the error occurred.

# One limitation: this lock-file approach can leave a stale lock after a hard crash such as `kill -9`. For production scripts, `flock` is usually safer.
