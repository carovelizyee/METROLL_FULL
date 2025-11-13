public class BulkOLIsCSVParser {
    
    public static List<String> ExtractAllCSVLines(string csv) {

        csv = csv.replace('""', 'DOUBLE__QUOTES');

        List<String> lines = new List<String>();
        while (csv.length() > 0) {
            String line = extractFirstLine(csv);
            lines.add(line);
            if(line.length() != csv.length())
            	csv = csv.substring(line.length() + 1);
            else
               csv = ''; 
        }

        return lines;
    }

    public static List<Map<String, String>> ExtractCSVMap(String headersLine, List<String> lines) {

        List<Map<String, String>> toReturn = new List<Map<String, String>>();

        List<String> headers = new List<String>();
        while (headersLine.length() > 0) {
            String value = extractFirstValue(headersLine);
            headersLine = headersLine.substring(value.length());
            if (headersLine.length() > 0)
                headersLine = headersLine.substring(1);
            value = cleanCSVValue(value);
            headers.add(value);
        }

        for (integer i = 0; i < lines.size(); i++) {
            String valuesLine = lines[i];
            Map<String, String> lineMap = new Map<String, String>();
            integer cnt = 0;
            while (valuesLine.length() > 0) {
                String value = extractFirstValue(valuesLine);
                valuesLine = valuesLine.substring(value.length());
                if (valuesLine.length() > 0)
                    valuesLine = valuesLine.substring(1);
                value = cleanCSVValue(value);
                if (cnt < headers.size()) {
                    lineMap.put(headers[cnt], value);
                }
                cnt++;
            }
            toReturn.add(lineMap);
        }

        return toReturn;
    }

    private static string extractFirstLine(string csv) {

        string line = '';
        boolean inQuotes = false;
        while (csv.length() > 0) {
            integer firstQuote = csv.indexOf('"');
            integer firstNewLine = csv.indexOf('\n');
            if (firstNewLine == -1) { line += csv; return line;
            }
            if (firstQuote == -1) {
                line += csv.substring(0, firstNewLine);
                return line;
            }
            if (firstQuote < firstNewLine) { inQuotes = !inQuotes;
                line += csv.substring(0, firstQuote + 1); csv = csv.substring(firstQuote + 1);
            } else {
                if (inQuotes) {
                    line += csv.substring(0, firstNewLine + 1);
                    csv = csv.substring(firstNewLine + 1);
                } else {
                    line += csv.substring(0, firstNewLine);  return line;
                }
            }
        }
        return line;
    }

    private static string extractFirstValue(string csvLine) {

        string value = '';
        boolean inQuotes = false;
        while (csvLine.length() > 0) {
            integer firstQuote = csvLine.indexOf('"');
            integer firstComma = csvLine.indexOf(',');
            if (firstComma == -1) {
                value += csvLine;
                return value;
            }
            if (firstQuote == -1) {
                value += csvLine.substring(0, firstComma);
                return value;
            }
            if (firstQuote < firstComma) {
                inQuotes = !inQuotes;
                value += csvLine.substring(0, firstQuote + 1);
                csvLine = csvLine.substring(firstQuote + 1);
            } else {
                if (inQuotes) {
                    value += csvLine.substring(0, firstComma + 1);
                    csvLine = csvLine.substring(firstComma + 1);
                } else {
                    value += csvLine.substring(0, firstComma);
                    return value;
                }
            }
        }
        return value;
    }

    private static string cleanCSVValue(string value) {
        if (value == null) return null;
        
        value = value.trim();

        if (value.startsWith('"') && value.endsWith('"') && value.length() > 1) { value = value.substring(1, value.length() - 1);
        }

        value = value.replace('DOUBLE__QUOTES', '"');

        return value;
    }

}