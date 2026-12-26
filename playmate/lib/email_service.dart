// Booking confirmation email, sent from the player's own email app (no server or keys needed).
import 'app_state.dart';

String confirmationSubject(Booking b) => 'Play-Mate booking confirmed: ${b.sport}, ${AppState.dateLabel(b.start)}';

String confirmationBody(Booking b, Account a) => '''
Hi ${a.name.split(' ').first},

Your Play-Mate ${b.type == 'host' ? 'booking' : 'spot'} is confirmed.

Sport: ${b.sport}
When: ${AppState.dateLabel(b.start)}, ${AppState.timeLabel(b.start)}
Where: ${b.venue}
${b.price != null ? 'Price: EGP ${b.price}\n' : ''}Booking ID: #${b.id}

Play fair and have fun!
The Play-Mate team''';
