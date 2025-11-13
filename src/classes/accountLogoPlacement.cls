/**
 * Created by cveli on 5/15/2023.
 */

public class accountLogoPlacement {

        @InvocableMethod(label='Update Logo' description='Updates the lastest logo' category='Account')
        public static List<String> updateLogo(List<ID> ids) {
            List<string> results = new  List<String>();
            List<Account> accounts = [
                    SELECT id, name, Label_Logo_Id__c,
                    (SELECT id, ContentDocumentId, ContentDocument.CreatedDate from ContentDocumentLinks order by ContentDocument.createddate DESC LIMIT 1)
                    from Account
                    WHERE id = :ids];

            system.debug(accounts);

            map<id,Account> contentDocID = new Map<Id, Account>();
            for(Account acc: accounts){
                contentDocID.put(acc.ContentDocumentLinks[0].ContentDocumentId, acc );
            }

            system.debug(contentDocID);

            List<ContentVersion> contentVersions = [select id,ContentDocumentId from ContentVersion
            where ContentDocumentId = :contentDocID.keySet()];

            for(contentVersion cv: contentVersions){
                Account acc = contentDocID.get(cv.ContentDocumentId);
                acc.Label_Logo_Id__c = cv.id;
            }

            List<Database.SaveResult> updateResults = Database.update(accounts,true);
            for(Database.SaveResult updateResult: updateResults){
                if(updateResult.success){
                    results.add('Account updated sucessfully:' + updateResult.id);
                }
                else {
                    results.add('Account updated with errors:' + updateResult.id + updateResult.getErrors().toString());
                }
            }

            return results;
        }

}