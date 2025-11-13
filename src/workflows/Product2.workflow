<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Populate_Product_Duplicate_Field</fullName>
        <description>Populates the &quot;Product Name Duplicate Test&quot; field with product name and family</description>
        <field>Product_Name_Duplicate_Test__c</field>
        <formula>TEXT(Family) &amp; &quot;-&quot; &amp;  Name</formula>
        <name>Populate Product Duplicate Field</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Roof_Pitch_Required</fullName>
        <field>Requires_Roof_Pitch__c</field>
        <literalValue>1</literalValue>
        <name>Roof Pitch Required</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Work_Order_Atachment_Req</fullName>
        <field>Work_Order_Attachment_Required__c</field>
        <literalValue>1</literalValue>
        <name>Work Order Atachment Req</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Work_Order_Image_Atachment_Req</fullName>
        <field>Work_Order_Attachment_Required__c</field>
        <literalValue>1</literalValue>
        <name>Work Order Image Atachment Req</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Eave Struts%2FReq Roof Pitch</fullName>
        <actions>
            <name>Roof_Pitch_Required</name>
            <type>FieldUpdate</type>
        </actions>
        <actions>
            <name>Work_Order_Image_Atachment_Req</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Product2.Products__c</field>
            <operation>equals</operation>
            <value>Eave Struts</value>
        </criteriaItems>
        <description>If product is eve struts, then a roof patch is required.</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Product - Test for Duplicate Product Name</fullName>
        <actions>
            <name>Populate_Product_Duplicate_Field</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Test if a record that is about to be saved has a duplicate product name to warn user.</description>
        <formula>OR(  ISBLANK(  Product_Name_Duplicate_Test__c  ) ,  ISCHANGED( Name ) ,  ISCHANGED(  Family  )  )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>Punched%2FWork Order Required</fullName>
        <actions>
            <name>Work_Order_Atachment_Req</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Product2.Punched__c</field>
            <operation>equals</operation>
            <value>True</value>
        </criteriaItems>
        <description>If punched is selected, a work order attachment is required</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
</Workflow>
