@echo off
echo Testing statistics endpoint...
curl -X GET "http://localhost:8100/api/programmes/statistiques" ^
     -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhYmlyQGdtYWlsLmNvbSIsImlhdCI6MTczNTk5NzI1MywiZXhwIjoxNzM2MDgzNjUzfQ.Qs3Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8Ej8" ^
     -H "Content-Type: application/json"
echo.
echo Test completed.
pause