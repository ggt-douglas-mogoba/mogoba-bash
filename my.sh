#!/bin/bash

users=("Alice", "Bob", "Charlie", "David")

while true; do
    echo "==============================================="
    echo "User Management Menu"
    echo "1. View Users"
    echo "2. Add User"
    echo "3. Search User"
    echo "4. Exit"
    read -p "Enter an option : "  option

    case $option in
        1)
            echo ""
            echo "Current Users:"
            for user in "${users[@]}"; do
                echo "- $user"
            done
            ;;

        2)
            read -p "Enter username: " newUser

            if [ -z "$newUser" ]; then
                echo "Username cannot be empty."
            else
                users+=("$newUser")
                echo "User  '$newUser' added successfully."
            fi
            ;;
        3)
            read -p "Enter username to search: " search
            found=0

            for user in "${users[@]}"; do
                if [ "$user" == "$search" ]; then
                    echo "User '$search' found."
                    found=1
                    break
                fi
            done
             if [ $found -eq 1 ]; then
                echo "User '$search' found."
            else
                echo "User '$search' not found."
            fi
            ;;
        4)
            echo "Goodbye!"
            break
            ;;

        *)
            echo "Invalid option. Please try again."
            ;;
    esac
done
