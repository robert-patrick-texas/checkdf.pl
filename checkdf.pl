#!/usr/bin/perl -wT

# check disk space using df
#
# version 2.0
#
# Written by Robert Patrick in early 2000s, last updated September 3, 2007
# Continues to work great on common Linux distros as of 2026 and beyond!

# Don't allow Linux hosts to run out of disk space without alerting
# you and/or your team with a simple email that only calls for help
# when necessary. The trivial fix is a simple tool like this.

# This script depends on df which is included with nearly all Linux distros,
# and a sendmail CLI compatible executable setup as an MTA to relay email.

# All mounted volumes are checked, any that exceed the threshold percentage
# will trigger an alert email so you can take action.

# If you don't have an SMTP MTA installed, use postfix which adds the needed
# sendmail binary (apt install postfix, dnf install postfix, etc.).

# Best to call this script from cron; drop it in /etc/cron.hourly.
# This script will send an email when disk usage exceeds threshold.

# This script is free software and licensed under the same terms as Perl itself.
# You can redistribute and/or modify this script under the terms of either the
# GNU General Public License or the Artistic License.


 use strict;
 use Sys::Hostname;

 my $threshold = '85'; # percentage at or above which to alert

 my $recipients = 'your-address@example.com, otheraddress@example.com';
 # csv string of email addresses to notify if usage threshold is exceeded on any disk


 $ENV{PATH} = "/bin:/usr/bin:/sbin:/usr/sbin";

 my @df = `df -lH`; # disk free input from df utility
 my $from = 'check_df.pl'; # script sending from address
 my (@notification, $lookahead_pointer);

 foreach (@df) {
        chomp;
        $lookahead_pointer++;
        next if ($_ =~ /cdrom/);
        my @fields = split(/\s+/, $_);
        next if ($fields[0] !~ /^\/dev/); # skip if first field doesn't start with /dev
        unless ($fields[$#fields - 1] =~ /^\d/) { # lookahead if usage field not numeric
                # lookahead copes with long /dev/names that cause df output statements
                #  to span two lines (e.g. '/dev/mapper/VolGroup00-LogVol00')
                my $device_name = $fields[0];
                @fields = split(/\s+/, $df[$lookahead_pointer]);
                unshift(@fields, $device_name);
        }
        $fields[$#fields - 1] =~ s/%$//;  # remove % from usage field so we can compare

        if ($fields[$#fields - 1] >= $threshold) {
                # if threshold exceeded, add partition and usage to notification 
                push (@notification, "$fields[$#fields] $fields[$#fields - 1]%");
        }
 }

 if (@notification) {
        unless (open(PIPE,"| sendmail -t")) {
                my $event = "ERROR - $0 failed to open pipe for threshold notification, $!";
                system("logger", "$event");
                die("$event");
        }
        my $hostname = hostname();
        $| = 1; # set autoflush
        print PIPE "From: $from\nTo: $recipients\nSubject: $hostname disk usage\n\n";
        print PIPE "Warning!!!\n\nDisk usage on $hostname is above $threshold%\n\n";
        foreach (@notification) {
                print PIPE "$_\n";
        }
        close (PIPE);
 }

1;
__END__
