<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>QLE_Disclosure</fullName>
        <field>Disclosure__c</field>
        <formula>Product__r.Disclosure__c</formula>
        <name>QLE Disclosure</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>QLE_Set_description_with_dimensions</fullName>
        <field>Line_Item_Description__c</field>
        <formula>Product__r.Description &amp; &quot; &quot; &amp; BR() &amp;
&quot;[&quot; &amp; Length_Dimensions__c &amp; &quot; - (&quot; &amp;  TEXT (Total_Length_in_Inches__c) &amp; &quot; inches)] - &quot; &amp;  TEXT(Num_Qty_of_Pieces__c) &amp; &quot;pcs &quot; &amp; BR() &amp;
&quot;To be field cut &quot; &amp; BR() &amp;

IF(ISBLANK(Roof_Pitch__c), &quot;&quot;,&quot;(Roof Pitch: &quot; &amp; Roof_Pitch__c + &quot;)&quot; &amp; BR()) &amp;
IF(ISBLANK(Piece_Mark__c), &quot;&quot;,&quot;*** PIECE MARK: &quot; &amp; Piece_Mark__c+ &quot; ***&quot; &amp; BR())</formula>
        <name>QLE - Set description with dimensions</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Non_QTY_QLE_description</fullName>
        <description>Update line description that have length dimensions and pieces</description>
        <field>Line_Item_Description__c</field>
        <formula>Product__r.Description &amp; BR() &amp;
&quot;Number of Pieces: &quot; &amp; TEXT( Num_Qty_of_Pieces__c ) &amp; BR() &amp;
&quot;Length Dimensions: &quot; &amp; Length_Dimensions__c &amp; BR() &amp;
&quot;Length in Inches: &quot; &amp; TEXT( Total_Length_in_Inches__c ) &amp; BR() &amp;
Special_Notes__c &amp;
If(OR(ISPICKVAL(Flat_or_Striated__c,&quot;Flat&quot;),ISPICKVAL(Flat_or_Striated__c,&quot;Striated&quot;)),&quot;(Flat Or Striated: &quot; &amp; TEXT( Flat_or_Striated__c) &amp; &quot;)&quot; &amp; BR(), &quot;&quot;) &amp;
IF(ISBLANK(Roof_Pitch__c), &quot;&quot;,&quot;(Roof Pitch: &quot; &amp; Roof_Pitch__c + &quot;)&quot; &amp; BR())&amp;
IF(ISBLANK(Piece_Mark__c), &quot;&quot;,&quot;*** PIECE MARK: &quot; &amp; Piece_Mark__c + &quot; ***&quot; &amp; BR()) &amp;
IF(NOT(Top_Sheet_Requested__c), &quot;&quot;,&quot;***FULL TOP COVER SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Sheet_Requested__c), &quot;&quot;,&quot;*** FULL BOTTOM COVER SHEET ***&quot; &amp; BR()) &amp; 
IF(NOT(Bottom_Fork_Coversheets_Requested__c), &quot;&quot;,&quot;*** BOTTOM (6&apos;) COVER SHEET ***&quot; &amp; BR()) &amp;
IF(ISBLANK(Disclosure__c), &quot;&quot;,&quot;** Disclosure: &quot; &amp; Disclosure__c + &quot; **&quot; &amp; BR())</formula>
        <name>Update Non QTY QLE description</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_QLE_Quote_Quantity</fullName>
        <description>Copy calculated quantity to quantity</description>
        <field>valQty__c</field>
        <formula>Quote_Quantity__c</formula>
        <name>Update QLE Quote Quantity</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_QTY_QLE_description</fullName>
        <description>Concatenate product description and special notes</description>
        <field>Line_Item_Description__c</field>
        <formula>Product__r.Description &amp; BR() &amp;
 Special_Notes__c &amp;
IF(ISBLANK(Roof_Pitch__c), &quot;&quot;,&quot;(Roof Pitch: &quot; &amp; Roof_Pitch__c + &quot;)&quot; &amp; BR()) &amp;
if(OR(ISPICKVAL(Flat_or_Striated__c,&quot;Flat&quot;),ISPICKVAL(Flat_or_Striated__c,&quot;Striated&quot;)),&quot;(Flat Or Striated: &quot; &amp; TEXT( Flat_or_Striated__c) &amp; &quot;)&quot; &amp; BR(), &quot;&quot;) &amp;
IF(ISBLANK(Piece_Mark__c), &quot;&quot;,&quot;*** PIECE MARK: &quot; &amp; Piece_Mark__c+ &quot; ***&quot; &amp; BR()) &amp;
IF(NOT(Top_Sheet_Requested__c), &quot;&quot;,&quot;*** TOP SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Sheet_Requested__c), &quot;&quot;,&quot;*** BOTTOM SHEET ***&quot; &amp; BR()) &amp;
IF(ISBLANK(Disclosure__c), &quot;&quot;,&quot;** Disclosure: &quot; &amp; Disclosure__c + &quot; **&quot; &amp; BR())</formula>
        <name>Update QTY QLE description</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>QLE - Non-QTY Record Type Line Description</fullName>
        <actions>
            <name>Update_Non_QTY_QLE_description</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when quote line description needs to be set or updated</description>
        <formula>AND( OR( ISCHANGED( Num_Qty_of_Pieces__c ), ISCHANGED( Bottom_Fork_Coversheets_Requested__c),ISCHANGED( Bottom_Sheet_Requested__c),ISCHANGED( Top_Sheet_Requested__c), ISCHANGED(Disclosure__c), ISCHANGED( Length_Feet__c ), ISCHANGED( Length_Inches__c ), ISCHANGED(  Length_Fraction_of_Inches__c  ), ISCHANGED( Product__c ), ISCHANGED(Flat_or_Striated__c),ISCHANGED(  Roof_Pitch__c ),ISCHANGED(   Piece_Mark__c ),  ISNEW() ), RecordType.DeveloperName &lt;&gt; &quot;QTY&quot; )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>QLE - Non-QTY Record Type Qty Ordered</fullName>
        <actions>
            <name>Update_QLE_Quote_Quantity</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when Qty ordered can be set or updated</description>
        <formula>AND( OR(  ISCHANGED( Num_Qty_of_Pieces__c ),  ISCHANGED( Length_Feet__c ),  ISCHANGED( Length_Inches__c ),  ISCHANGED( Length_Fraction_of_Inches__c ),  ISNEW() ),  RecordType.DeveloperName &lt;&gt; &quot;QTY&quot; )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>QLE - Qty Record Type Line Description</fullName>
        <actions>
            <name>Update_QTY_QLE_description</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when order line item description needs to be set or updated</description>
        <formula>AND( RecordType.DeveloperName = &quot;QTY&quot;, OR( ISNEW(),ISCHANGED(Disclosure__c), ISCHANGED(Flat_or_Striated__c), ISCHANGED( Product__c ),ISCHANGED( Piece_Mark__c),ISCHANGED( Roof_Pitch__c) ) )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>QLE Disclosure</fullName>
        <actions>
            <name>QLE_Disclosure</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <formula>True</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
</Workflow>
