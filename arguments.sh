echo "Script Name: $0"

echo "First Argument: $1"
echo "Second Argument: $2"
echo "Third Argument: $3"

echo "Total Arguments: $#"              #  Total  args

echo "All Arguments: $@"                 #  All arguments, individually when quoted

echo "All Arguments as String: $*"       #  All arguments, joined when quoted

echo "Process ID: $$"                    # 	Process ID of the shell


# bash arguments.sh Rushikesh AWS DevOps