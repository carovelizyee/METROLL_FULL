<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Update_Other_PO_Line_Description</fullName>
        <description>Take existing free text and then concatenate with standard description from non inventory item.</description>
        <field>Line_Item_Description__c</field>
        <formula>Non_Inventory_Item_Name__r.Item_Description__c &amp; &quot; - &quot; &amp;  Line_Item_Description__c</formula>
        <name>Update Other PO Line Description</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Other PO Line created</fullName>
        <actions>
            <name>Update_Other_PO_Line_Description</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Purchase_Order__c.Custom_Cloned__c</field>
            <operation>equals</operation>
            <value>False</value>
        </criteriaItems>
        <description>Rule executed when Other PO Line first created</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
