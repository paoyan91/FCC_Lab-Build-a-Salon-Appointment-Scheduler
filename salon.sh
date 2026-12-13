#! /bin/bash

#services:1.cut 2.color 3.perm 4.style 5.trim

#You should display a numbered list of the services you offer before the first prompt for input, each with the format #) <service>. For example, 1) cut, where 1 is the service_id

echo  -e "\n~~~~~ MY SALON ~~~~~\n"
PSQL="psql --username=freecodecamp --dbname=salon -t -A -c"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo $1
  fi
  #run service selection function
  CHOOSE_SERVICE
  
}

CHOOSE_SERVICE() {
  TEST_PSQL=$($PSQL "SELECT * FROM services")
  
  echo "$TEST_PSQL" | while IFS='|' read ID SERVICE
  do
    echo "$ID) $SERVICE"
  done

  read SERVICE_ID_SELECTED

  if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED'")
    
    if [[ -z $SERVICE_NAME ]]
    then
      #not found service_name
      MAIN_MENU "I could not find that service. What would you like today?"
    
    else
      #found service_id -> ask for customer info
      echo -e "What's your phone number?"
      read CUSTOMER_PHONE
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
      #IF NO customer info register
      if [[ -z $CUSTOMER_ID ]]
      then
        echo "I don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        #add new customer info
        INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
        #echo -e "registered new customer: $NAME | $CUSTOMER_PHONE"
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
      fi

      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
      echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
      read SERVICE_TIME
      #queries to appointments table
      INSERT_APPOINT=$($PSQL "INSERT INTO appointments(service_id, time, customer_id) VALUES('$SERVICE_ID_SELECTED', '$SERVICE_TIME','$CUSTOMER_ID')")
      
      echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
      
    fi
  else
    MAIN_MENU "I could not find that service. What would you like today?"
  fi
}

MAIN_MENU

#If you pick a service that doesn't exist, you should be shown the same list of services again

#Your script should prompt users to enter a service_id, phone number, a name if they aren’t already a customer, and a time. You should use read to read these inputs into variables named SERVICE_ID_SELECTED, CUSTOMER_PHONE, CUSTOMER_NAME, and SERVICE_TIME

#If a phone number entered doesn’t exist, you should get the customers name and enter it, and the phone number, into the customers table

#You can create a row in the appointments table by running your script and entering 1, 555-555-5555, Fabio, 10:30 at each request for input if that phone number isn’t in the customers table. The row should have the customer_id for that customer, and the service_id for the service entered

#After an appointment is successfully added, you should output the message I have put you down for a <service> at <time>, <name>. For example, if the user chooses cut as the service, 10:30 is entered for the time, and their name is Fabio in the database the output would be I have put you down for a cut at 10:30, Fabio. Make sure your script finishes running after completing any of the tasks above, or else the tests won't pass