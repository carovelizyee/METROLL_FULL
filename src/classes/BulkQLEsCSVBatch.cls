public class BulkQLEsCSVBatch implements Database.Stateful, Database.Batchable<String> {

    private Id cdId { get; set; }
    private string headersLine { get; set; }
    private List<string> lines { get; set; }
    private List<Id> successes { get; set; }
    private List<string> errors { get; set; }
    private Integer batchGroup { get; set; }

    public BulkQLEsCSVBatch(string headersLine, List<string> lines, Id cdId) {
        this.cdId = cdId;
        this.headersLine = headersLine;
        this.lines = lines;
        this.successes = new List<Id>();
        this.errors = new List<string>();
    }
    
	public List<String> start(Database.BatchableContext BC) {
        batchGroup = 0;
		return lines;
	}

	public void execute(Database.BatchableContext BC, List<String> scope) {
        List<Map<String, String>> csvMapList = BulkOLIsCSVParser.ExtractCSVMap(headersLine, scope);

        List<Quote_Line_Estimate__c> QLEs = BulkQLEsCSVHelper.BuildQLEs(csvMapList,cdId,batchGroup);

        Schema.SObjectField primaryKey = Quote_Line_Estimate__c.Fields.Id;
        Database.UpsertResult[] srList = Database.upsert(QLEs,false);
        Integer lineInCSV = 1;
        for (Database.UpsertResult sr : srList) {
            lineInCSV++;
            if (sr.isSuccess()) {
                successes.add(sr.id);
            } else {
                string error = '';
                for (Database.Error err : sr.getErrors()) {
                    
                    if (error != '') {
                        error += '\n';
                    }
                    if(error == ''){
                        error += 'Error on csv line: ' + (lineInCSV+(batchGroup*20));
                        error += '\n';
                    }
                    error += '[' + err.getFields() + '] ' + err.getStatusCode() + ' : ' + err.getMessage();
                }
                errors.add(error);
            }
        }
        batchGroup++;
	}
	
	public void finish(Database.BatchableContext BC) {

        if (cdId != null) {
            try {
                delete new ContentDocument(Id = cdId);
            } catch(Exception ex) {}
        }

        string body = '';
        if (errors.size() > 0) {
            body += 'Errors: \n\n';
            for (String error : errors) {
                body += error + '\n';
            }
        }
        /**if (successes.size() > 0) {
            body += 'Saved Ids: \n\n';
            for (Id success : successes) {
                body += success + '\n';
            }
        }**/

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new List<String> { UserInfo.getUserEmail() });//'ashley@omnivodigital.com'
        mail.setSenderDisplayName('BulkQLEs Upload Job');
        mail.setSubject('Upload results: ' + successes.size() + ' saved, ' + errors.size() + ' errors');
        mail.setUseSignature(false);
        mail.setPlainTextBody(body);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
	}
}