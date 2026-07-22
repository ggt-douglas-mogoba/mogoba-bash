
#!/bin/bash

# Variables
DATA_DIR="./data"
USER_FILE="$DATA_DIR/users.txt"

# Create storage directory and file
mkdir -p "$DATA_DIR"
touch "$USER_FILE"

while true
do
    echo
    echo "========================"
    echo " User Management System"
    echo "========================"
    echo "1. View users"
    echo "2. Add user"
    echo "3. Search user"
    echo "4. Delete user"
    echo "5. Update user"
    echo "6. Show user report"
    echo "7. Find user data file"
    echo "8. Exit"

    read -p "Choose an option: " option

    case "$option" in

        1)
            echo
            echo "Current users:"

            if [ ! -s "$USER_FILE" ]
            then
                echo "No users found."
            else
                # xargs processes each username
                cat "$USER_FILE" | xargs -n1 echo "-"
            fi
            ;;

        2)
            read -p "Enter username: " username

            if [ -z "$username" ]
            then
                echo "Username cannot be empty."

            elif grep -qx "$username" "$USER_FILE"
            then
                echo "$username already exists."

            else
                echo "$username" >> "$USER_FILE"
                echo "$username added successfully."
            fi
            ;;

        3)
            read -p "Enter username to search: " username

            if grep -qi "^$username$" "$USER_FILE"
            then
                echo "$username exists."
            else
                echo "$username was not found."
            fi
            ;;

        4)
            read -p "Enter username to delete: " username

            if grep -qx "$username" "$USER_FILE"
            then
                # sed removes the matching line
                sed -i "/^${username}$/d" "$USER_FILE"
                echo "$username deleted successfully."
            else
                echo "$username was not found."
            fi
            ;;

        5)
            read -p "Enter current username: " old_username

            if grep -qx "$old_username" "$USER_FILE"
            then
                read -p "Enter new username: " new_username

                if [ -z "$new_username" ]
                then
                    echo "New username cannot be empty."

                elif grep -qx "$new_username" "$USER_FILE"
                then
                    echo "$new_username already exists."

                else
                    # sed replaces the old username
                    sed -i "s/^${old_username}$/${new_username}/" "$USER_FILE"
                    echo "$old_username updated to $new_username."
                fi
            else
                echo "$old_username was not found."
            fi
            ;;

        6)
            echo
            echo "User Report"
            echo "-----------"

            if [ ! -s "$USER_FILE" ]
            then
                echo "No users found."
            else
                # awk adds line numbers and formats the output
                awk '{
                    printf "%d. %-20s Length: %d characters\n",
                    NR, $0, length($0)
                }' "$USER_FILE"

                total_users=$(awk 'END {print NR}' "$USER_FILE")
                echo
                echo "Total users: $total_users"
            fi
            ;;

        7)
            echo "Searching for users.txt..."

            # find locates the file
            found_file=$(find . -type f -name "users.txt" 2>/dev/null)

            if [ -n "$found_file" ]
            then
                echo "File found:"
                echo "$found_file"
            else
                echo "users.txt was not found."
            fi
            ;;

        8)
            echo "Goodbye!"
            break
            ;;

        *)
            echo "Invalid option."
            ;;
    esac
done


# Make it executable and run it:

# ```bash
# chmod +x user-manager.sh
# ./user-manager.sh
# ```

# ## How the new commands work

# ### `find`

# ```bash
# find . -type f -name "users.txt"
# ```

# Meaning:

# * `.` — search from the current directory
# * `-type f` — search only for files
# * `-name "users.txt"` — search for a file with that name

# ---

# ### `xargs`

# ```bash
# cat "$USER_FILE" | xargs -n1 echo "-"
# ```

# It takes usernames from the file and passes them to `echo`.

# Given:

# ```text
# Alice
# Bob
# Douglas
# ```

# It prints:

# ```text
# - Alice
# - Bob
# - Douglas
# ```

# `-n1` means process one argument at a time.

# A safer and simpler equivalent would be:

# ```bash
# xargs -n1 printf -- '- %s\n' < "$USER_FILE"
# ```

# ---

# ### `sed`

# Delete a username:

# ```bash
# sed -i "/^${username}$/d" "$USER_FILE"
# ```

# * `-i` — modify the file directly
# * `^` — beginning of the line
# * `$` — end of the line
# * `d` — delete the matching line

# Update a username:

# ```bash
# sed -i "s/^${old_username}$/${new_username}/" "$USER_FILE"
# ```

# * `s` — substitute
# * Replace the old username with the new username

# ---

# ### `awk`

# ```bash
# awk '{
#     printf "%d. %-20s Length: %d characters\n",
#     NR, $0, length($0)
# }' "$USER_FILE"
# ```

# Important parts:

# * `NR` — current line number
# * `$0` — the complete current line
# * `length($0)` — number of characters in the username
# * `printf` — formatted output

# Example output:

# ```text
# 1. Alice                Length: 5 characters
# 2. Bob                  Length: 3 characters
# 3. Douglas              Length: 7 characters
# ```

# To count users:

# ```bash
# awk 'END {print NR}' "$USER_FILE"
# ```

# `END` means execute after reading the whole file.
