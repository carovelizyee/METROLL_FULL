<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Coil_Usage_Error</fullName>
        <description>Coil Usage Error</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Coil_Usage_error</template>
    </alerts>
    <fieldUpdates>
        <fullName>Change_WO_Status_In_Progress</fullName>
        <description>Change WO Status to In Progress</description>
        <field>Status__c</field>
        <literalValue>In Progress</literalValue>
        <name>Change WO Status In Progress</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
        <targetObject>Work_Order_No__c</targetObject>
    </fieldUpdates>
    <rules>
        <fullName>New coil usage record created</fullName>
        <actions>
            <name>Change_WO_Status_In_Progress</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Coil_Usage__c.Name</field>
            <operation>notEqual</operation>
        </criteriaItems>
        <description>Change WO Status when new Coil usage created against WO</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
