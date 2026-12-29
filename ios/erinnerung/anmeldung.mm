// Anmelden mit Apple und Google (Wunsch des Nutzers 29.12.2026): zeigt die Anmeldeseite im sicheren Fenster von Apple.
// Das Spiel (scripts/managers/Anbieter.gd) schreibt anmeldung_start.json {"url": "https://..."} nach "Documents",
// zurueck kommt anmeldung_antwort.txt mit der Adresse greentycoon://anmeldung?... oder "fehler=abgebrochen".
#import <AuthenticationServices/AuthenticationServices.h>
#import <UIKit/UIKit.h>

API_AVAILABLE(ios(13.0))
@interface GTAnmeldung : NSObject <ASWebAuthenticationPresentationContextProviding>
@end

@implementation GTAnmeldung
- (ASPresentationAnchor)presentationAnchorForWebAuthenticationSession:(ASWebAuthenticationSession *)session {
	for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
		if ([s isKindOfClass:[UIWindowScene class]] && ((UIWindowScene *)s).windows.count > 0) {
			return ((UIWindowScene *)s).windows.firstObject;
		}
	}
	return [[UIWindow alloc] init];
}
@end

static ASWebAuthenticationSession *sitzung = nil;
static GTAnmeldung *halter = nil;

static NSString *ort(NSString *name) {
	return [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:name];
}

static void antworte(NSString *t) {
	[t writeToFile:ort(@"anmeldung_antwort.txt") atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

// jede Sekunde vom Takt in erinnerung.mm, immer im Hauptfaden
void anmeldung_pruefen() {
	NSString *p = ort(@"anmeldung_start.json");
	NSData *roh = [NSData dataWithContentsOfFile:p];
	if (roh == nil) {
		return;
	}
	[[NSFileManager defaultManager] removeItemAtPath:p error:nil];
	NSDictionary *d = [NSJSONSerialization JSONObjectWithData:roh options:0 error:nil];
	NSURL *url = [d isKindOfClass:[NSDictionary class]] && [d[@"url"] isKindOfClass:[NSString class]] ? [NSURL URLWithString:d[@"url"]] : nil;
	if (url == nil || ![url.scheme isEqualToString:@"https"]) {
		antworte(@"fehler=anbieter");
		return;
	}
	halter = [[GTAnmeldung alloc] init];
	sitzung = [[ASWebAuthenticationSession alloc] initWithURL:url callbackURLScheme:@"greentycoon" completionHandler:^(NSURL *zurueck, NSError *fehler) {
		antworte(zurueck != nil ? zurueck.absoluteString : @"fehler=abgebrochen");
		sitzung = nil;
	}];
	sitzung.presentationContextProvider = halter;
	if (![sitzung start]) {
		antworte(@"fehler=anbieter");
	}
}
