@isTest
public class Tier1WillCallCadenceAssignmentTest {
    @isTest
    static void testCadenceAssignment() {
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Contact');
        insert contact;

        List<ActionCadenceTracker> trackers = new List<ActionCadenceTracker>();
        String jsonObject = '';
        jsonObject +=   '[{';
        jsonObject +=       '"attributes": {';
        jsonObject +=           '"type": "ActionCadenceTracker",';
        jsonObject +=           '"url": "/services/data/v56.0/sobjects/ActionCadenceTracker/0qB76000000GzO4EAK"';
        jsonObject +=       '},';
        jsonObject +=       '"Id": "0qB76000000GzO4EAK",';
        jsonObject +=       '"OwnerId": "' + UserInfo.getUserId() + '",';
        jsonObject +=       '"CreatedDate": "' + Datetime.now().addDays(-20).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSSZ') +'",';
        jsonObject +=       '"CreatedById": "005760000010oRMAAY",';
        jsonObject +=       '"ActionCadenceId": "77C760000004CBEEA2",';
        jsonObject +=       '"TargetId": "'+ contact.Id +'"';
        jsonObject +=   '}]';

        BatchTier1WillCallCadenceAssignment.FAKE_SCOPE_TEST_ONLY = (List<ActionCadenceTracker>)JSON.deserialize(jsonObject, List<ActionCadenceTracker>.class); 

        Test.startTest();
        Tier1WillCallCadenceAssignmentScheduler.scheduleMe('0 0 5 */14 * ?');
        Test.stopTest();
    }
}