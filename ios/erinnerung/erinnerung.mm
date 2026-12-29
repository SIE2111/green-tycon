// Eine einzige Erinnerung nach drei Tagen Pause (Wunsch des Nutzers 29.12.2026). Alles bleibt auf dem Geraet.
// Das Spiel (scripts/Erinnerung.gd) schreibt in seinen Ordner "Documents":
//   erinnerung.json        {"an": true, "titel": "...", "text": "..."}  -> wird beim Verlassen der App geplant
//   erinnerung_frage       leere Datei -> jetzt um Erlaubnis fragen
// Zurueck kommt erinnerung_status.txt: "offen", "ja" oder "nein".
#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>

static NSString *const KENNUNG = @"gt_pause";
static dispatch_source_t takt = nil;

static NSString *pfad(NSString *name) {
	return [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:name];
}

static void status_schreiben() {
	[[UNUserNotificationCenter currentNotificationCenter] getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *s) {
		NSString *t = @"ja";
		if (s.authorizationStatus == UNAuthorizationStatusNotDetermined) {
			t = @"offen";
		} else if (s.authorizationStatus == UNAuthorizationStatusDenied) {
			t = @"nein";
		}
		[t writeToFile:pfad(@"erinnerung_status.txt") atomically:YES encoding:NSUTF8StringEncoding error:nil];
	}];
}

static void weg() {
	UNUserNotificationCenter *c = [UNUserNotificationCenter currentNotificationCenter];
	[c removePendingNotificationRequestsWithIdentifiers:@[ KENNUNG ]];
	[c removeDeliveredNotificationsWithIdentifiers:@[ KENNUNG ]];
}

static void planen() {
	weg();
	NSData *roh = [NSData dataWithContentsOfFile:pfad(@"erinnerung.json")];
	if (roh == nil) {
		return;
	}
	NSDictionary *d = [NSJSONSerialization JSONObjectWithData:roh options:0 error:nil];
	if (![d isKindOfClass:[NSDictionary class]] || ![d[@"an"] isKindOfClass:[NSNumber class]] || ![d[@"an"] boolValue]
			|| ![d[@"titel"] isKindOfClass:[NSString class]] || ![d[@"text"] isKindOfClass:[NSString class]]) {
		return;
	}
	UNMutableNotificationContent *inhalt = [[UNMutableNotificationContent alloc] init];
	inhalt.title = d[@"titel"];
	inhalt.body = d[@"text"];
	inhalt.sound = [UNNotificationSound defaultSound];
	// in drei Tagen um 16 Uhr, nie in der Nacht oder in der Schule
	NSCalendar *k = [NSCalendar currentCalendar];
	NSDate *tag = [k dateByAddingUnit:NSCalendarUnitDay value:3 toDate:[NSDate date] options:0];
	NSDateComponents *z = [k components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:tag];
	z.hour = 16;
	z.minute = 0;
	UNCalendarNotificationTrigger *wann = [UNCalendarNotificationTrigger triggerWithDateMatchingComponents:z repeats:NO];
	UNNotificationRequest *r = [UNNotificationRequest requestWithIdentifier:KENNUNG content:inhalt trigger:wann];
	// ohne Erlaubnis nimmt iOS sie nicht an, dann passiert nichts
	[[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:r withCompletionHandler:nil];
}

void anmeldung_pruefen();   // anmeldung.mm

static void fragen() {
	NSFileManager *f = [NSFileManager defaultManager];
	NSString *p = pfad(@"erinnerung_frage");
	if (![f fileExistsAtPath:p]) {
		return;
	}
	[f removeItemAtPath:p error:nil];
	[[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound)
			completionHandler:^(BOOL ja, NSError *fehler) {
		status_schreiben();
	}];
}

void erinnerung_start() {
	NSNotificationCenter *n = [NSNotificationCenter defaultCenter];
	[n addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *x) {
		planen();
	}];
	[n addObserverForName:UIApplicationWillEnterForegroundNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *x) {
		weg();
		status_schreiben();
	}];
	weg();
	status_schreiben();
	takt = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
	dispatch_source_set_timer(takt, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), NSEC_PER_SEC, NSEC_PER_SEC / 5);
	dispatch_source_set_event_handler(takt, ^{
		fragen();
		anmeldung_pruefen();
	});
	dispatch_resume(takt);
}

void erinnerung_ende() {
}
