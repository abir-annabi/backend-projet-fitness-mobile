@echo off
REM Backend Progression Endpoint Test Script
REM Make sure your backend is running on port 8100

echo 🔍 Testing Progression Endpoint...
echo ==================================

REM First, get a JWT token (you'll need to replace with actual login)
echo 1. Login to get JWT token...

curl -s -X POST http://localhost:8100/api/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"adresseEmail\": \"abir@gmail.com\", \"motDePasse\": \"your_password_here\"}" > login_response.json

echo Login response saved to login_response.json
type login_response.json

echo.
echo 2. Testing progression endpoint with today's date...

REM Get today's date in YYYY-MM-DD format
for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
set "YY=%dt:~2,2%" & set "YYYY=%dt:~0,4%" & set "MM=%dt:~4,2%" & set "DD=%dt:~6,2%"
set "TODAY=%YYYY%-%MM%-%DD%"

echo Testing with today's date: %TODAY%

REM You'll need to manually extract the token from login_response.json and set it here
set "TOKEN=YOUR_JWT_TOKEN_HERE"

curl -s -X POST http://localhost:8100/api/progression/enregistrer ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer %TOKEN%" ^
  -d "{\"date\": \"%TODAY%\", \"platIds\": [1, 2], \"activiteIds\": [1], \"poidsJour\": 70.5, \"notes\": \"Test depuis script\"}" > progression_response.json

echo Progression response saved to progression_response.json
type progression_response.json

echo.
echo 3. Getting progression history...

curl -s -X GET http://localhost:8100/api/progression/historique ^
  -H "Authorization: Bearer %TOKEN%" > history_response.json

echo History response saved to history_response.json
type history_response.json

echo.
echo ==================================
echo 🏁 Test completed!
echo.
echo Next steps:
echo 1. Update the TOKEN variable in this script with your actual JWT token
echo 2. Update the password in the login request
echo 3. Check backend logs for detailed error messages
echo 4. Run the SQL verification script in your PostgreSQL client

pause