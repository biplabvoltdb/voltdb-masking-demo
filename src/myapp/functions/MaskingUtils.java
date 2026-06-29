package myapp.functions;

/**
 * Scalar UDF helpers for column-level data masking in VoltDB.
 *
 * Each public static method is registered as a SQL scalar function via
 * CREATE FUNCTION ... FROM METHOD (see functions.sql). They let a query
 * return only partially-visible values for sensitive columns (PII) such as
 * credit card numbers, emails and phone numbers.
 */
public class MaskingUtils {

    /**
     * Generic masking: keep the last 4 characters visible, replace the rest
     * with '*'. Strings of length <= 4 are fully masked as "****".
     */
    public String maskString(String input) {
        if (input == null) return null;
        int length = input.length();
        if (length <= 4) return "****";

        StringBuilder masked = new StringBuilder();
        for (int i = 0; i < length - 4; i++) {
            masked.append('*');
        }
        masked.append(input.substring(length - 4));
        return masked.toString();
    }

    /**
     * Digit-aware masking for credit cards / phone numbers. Keeps the last 4
     * digits visible, masks all other digits with '*', and preserves any
     * separators (spaces, '-', etc.) so the format stays readable.
     * e.g. "4111-1111-1111-1234" -> "****-****-****-1234"
     */
    public String maskLast4Digits(String input) {
        if (input == null) return null;

        int totalDigits = 0;
        for (int i = 0; i < input.length(); i++) {
            if (Character.isDigit(input.charAt(i))) totalDigits++;
        }

        StringBuilder masked = new StringBuilder();
        int digitsSeen = 0;
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            if (Character.isDigit(c)) {
                digitsSeen++;
                // reveal only the final 4 digits
                masked.append(digitsSeen > totalDigits - 4 ? c : '*');
            } else {
                masked.append(c); // keep separators
            }
        }
        return masked.toString();
    }

    /**
     * Email masking: keep the first character of the local part and the full
     * domain visible, mask the rest of the local part.
     * e.g. "john.doe@example.com" -> "j*******@example.com"
     */
    public String maskEmail(String input) {
        if (input == null) return null;
        int at = input.indexOf('@');
        if (at <= 0) return maskString(input); // not an email, fall back

        String local = input.substring(0, at);
        String domain = input.substring(at); // includes '@'

        StringBuilder masked = new StringBuilder();
        masked.append(local.charAt(0));
        for (int i = 1; i < local.length(); i++) {
            masked.append('*');
        }
        masked.append(domain);
        return masked.toString();
    }
}
