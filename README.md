Don't be that sys-admin responsible for servers that fail due to a full disk.

You don't need expensive third-party monitoring solutions to provide early warning as disk usage approaches the red line.

Place this small Perl script in your /etc/cron.hourly/ folder on any Linux host, ensure **postfix** or equivalent MTA is installed to handle sending email, and you're good to go.

Modify the email address variable near top of this script, and change the threshold percentage for your preference (e.g., 75, 85, 90, whatever works for your environment).

This script checks each mounted volume through Linux utility **df** and generates an email alert if any volume has more usage than allowed by the threshold.

Enjoy!
