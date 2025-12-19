#!/bin/bash

#check if docker installed
if ! command -v docker &> /dev/null; then   
# &> redirect the output and the error to null file
# /dev/null to not show the error
    echo "Docker is not installed. Installing..."
    #check if curl is installed 
    if ! command -v curl &> /dev/null; then 
        sudo apt install curl -y
    fi
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
else    
    echo "Docker is already instaled."
fi

# check if docker service is enabled
if ! systemctl is-active --quiet docker; then
    echo "Enabling Docker Service..."
    sudo systemctl start docker
    sudo systemctl enable docker
else
    echo "Docker service is already enabled."
fi         

echo "Docker setup complete!"

# kill any mysql active containers (if any)

# get the id of the running mysql container
container_id=$(sudo docker container ls --filter "ancestor=mysql" -q)

# check if the length of container_id is zero 
if ! [[ -z $container_id ]]; then   
    echo "Existing running mysql container found and being deleted.."
    sudo docker rm $container_id -f
fi    

#pull and run mysql container
sudo docker run --rm --name mysql-db -h mysql-db -e MYSQL_ROOT_PASSWORD=amin -d mysql:latest && echo "mysql container is running " 

for (( attempt = 1; attempt <= 9; attempt++ )); do  
    if sudo docker exec -it mysql-db mysql -uroot -pamin -e "select 1;" &> /de/null; then
        echo "Connected to successfully to mysql database engine"
        break
    else
        echo "Connection failed, attempting reconnection $attempt/9 ..."

        sleep 5
    fi        
done

# Create mysql database and table
sudo docker exec -i mysql-db mysql -w -uroot -pamin -e 'CREATE DATABASE namesdb; USE namesdb; Create TABLE passwd (name VARCHAR(20), uid INT,guid INT, comments VARCHAR(30), home_dir VARCHAR(30), default VARCHAR(30)')

# Read /etc/passwd and extract user information
# Use the cut command to extract the corresponding field and create arrays
_usernames=$(cut -d: -f1 /etc/passwd) #get the first field, -d: dielamete ris the :
_uids=$(cut -d: -f3 /etc/passwd)
_gids=$(cut -d: -f4 /etc/passwd)
_comments=$(cut -d: -f5 /etc/passwd)
_home_dirs=$(cut -d: -f6 /etc/passwd)
_default_shells=$(cut -d: -f7 /etc/passwd)

# we'll need to rebuild the arrays as the cut command osen't put it in a proper format
declare -a usernames uids gids primary_groups home_dirs default_shells

n=0
for name in $_usernames
do
    usernames[n]=$name
    ((n++))
done    

n=0
for name in $_uids
do
    uids[n]=$name
    ((n++))
done

n=0
for name in $_gids
do
    gids[n]=$name
    ((n++))
done

n=0
for name in $_comments
do
    comments[n]=$name
    ((n++))
done

n=0
for name in $_home_dirs
do
    home_dirs[n]=$name
    ((n++))
done

n=0
for name in $_default_shells
do
    default_shells[n]=$name
    ((n++))
done


#validationn of arrays
# for (( i=0; i<$n; i++))
#do
#   echo $(usernames[i] ${default_shells[i]})
#done

for (( i=0;i<$n;i++))
do
    sudo docker exec mysql-db mysql -w --show-warnings=0 -uroot -oamin -e "USE namesdb; INSERT INTO  passwd VALUES('${usernames[i]}', '${uids[i]}', '${gids[i]}', '${comments[i]}', '${home_dirs[i]}', '${default_shells}')" 2> /dev/null
done

echo "Data loaded successfully"