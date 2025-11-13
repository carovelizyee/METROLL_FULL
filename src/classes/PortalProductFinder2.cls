public without sharing class PortalProductFinder2 {
    
    @AuraEnabled
    public static ResponseWrapper getProducts(boolean clearanceItems) {
        
        Id parentAccountId = getParentAccountId();
        
        ResponseWrapper toReturn = new ResponseWrapper();

        // Filters
        toReturn.categories = [SELECT Title__c, Image__c, Help_URL__c, Order__c FROM Portal_Product__mdt ORDER BY Order__c];

        Schema.DescribeSObjectResult objDesc = Product2.sObjectType.getDescribe();
        List<Schema.PicklistEntry> ples;
        
        ples = objDesc.fields.getMap().get('Profile__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.profileSelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Gauge__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.gaugeSelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_1__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile1SelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_2__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile2SelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_3__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile3SelList.add(new SelOption(ple));
        }
        if (clearanceItems != true) { // We're using the Coil_Color_Text__c for the clearance items
            ples = objDesc.fields.getMap().get('Color__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                toReturn.colorSelList.add(new SelOption(ple));
            }
        }

        // Products
        if (clearanceItems == true) {
            Map<Id, Product2> productsMap = new Map<Id, Product2>();

            for (Clearance_Coil_to_Products__c cctp : [SELECT Id, Product__r.Products__c, Product__r.Profile__c, Product__r.Gauge__c, Product__r.Sub_Profile_1__c,
                                                                Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Color__c,
                                                                Product__r.Product_Specific_For_Account__c, Product__r.Pricing_Terms__c,
                                                                Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, 
                                                                Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c,
                                                                Discount_Sales_Price__c, Clearance_Product__r.Coil_Gauge__c, Clearance_Product__r.Coil_Color_Text__c
                                                            FROM Clearance_Coil_to_Products__c
                                                            WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true
                                                                AND Clearance_Product__r.Purchased__c = false AND Product__c != null
                                                                AND Clearance_Product__r.Active__c = true]) {
                toReturn.products.add(new SimpleProductWrapper(cctp));
                if (parentAccountId != null) {
                    if (cctp.Product__r.Product_Specific_For_Account__c == parentAccountId) {
                        toReturn.hasAccountSpecificProducts = true;
                    }
                }
            }

            for (Clearance_Product__c cp : [SELECT Id, ProductID__r.Products__c, ProductID__r.Profile__c, ProductID__r.Gauge__c, ProductID__r.Sub_Profile_1__c,
                                                    ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Color__c,
                                                    ProductID__r.Product_Specific_For_Account__c, ProductID__r.Pricing_Terms__c,
                                                    ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, 
                                                    ProductID__r.defaultUnitPriceTier3__c, ProductID__r.defaultUnitPriceTier4__c,
                                                    Sales_Price__c, Coil_Gauge__c, Coil_Color_Text__c
                                                FROM Clearance_Product__c
                                                WHERE RecordType.name = 'Finished Product' AND Approved_for_Portal__c = true
                                                AND Purchased__c = false AND Active__c = true]) {
                toReturn.products.add(new SimpleProductWrapper(cp));
                if (parentAccountId != null) {
                    if (cp.ProductID__r.Product_Specific_For_Account__c == parentAccountId) {
                        toReturn.hasAccountSpecificProducts = true;
                    }
                }
            }
        } else {
            string specificProductCriteria = '(Product_Specific_For_Account__c = null';
            if (parentAccountId != null) {
                specificProductCriteria += ' OR Product_Specific_For_Account__c = :parentAccountId';
            }
            specificProductCriteria += ')';

            string query = 'SELECT Products__c, Profile__c, Gauge__c, Sub_Profile_1__c, Sub_Profile_2__c, Sub_Profile_3__c, Color__c, Product_Specific_For_Account__c, Pricing_Terms__c,' +
                                ' defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c' +
                                ' FROM Product2 WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE' +
                                    ' AND Pricing_Terms__c != null AND IsActive = true AND ' + specificProductCriteria + 
                                    ' AND ((defaultUnitPriceTier0__c != null AND defaultUnitPriceTier0__c != 0)' +
                                            ' OR (defaultUnitPriceTier1__c != null AND defaultUnitPriceTier1__c != 0)' +
                                            ' OR (defaultUnitPriceTier2__c != null AND defaultUnitPriceTier2__c != 0)' +
                                            ' OR (defaultUnitPriceTier3__c != null AND defaultUnitPriceTier3__c != 0)' +
                                            ' OR (defaultUnitPriceTier4__c != null AND defaultUnitPriceTier4__c != 0))';

            for (Product2 prod : Database.query(query)) {
                toReturn.products.add(new SimpleProductWrapper(prod));
                if (parentAccountId != null) {
                    if (prod.Product_Specific_For_Account__c == parentAccountId) {
                        toReturn.hasAccountSpecificProducts = true;
                    }
                }
            }
        }

        if (clearanceItems == true) { // We're using the Coil_Color_Text__c for the clearance items
            Set<String> coilColors = new Set<String>();
            for (SimpleProductWrapper spw : toReturn.products) {
                if (spw.color != null && spw.color != '') {
                    coilColors.add(spw.color);
                }
            }
            toReturn.colorSelList = new List<SelOption>();
            for (String coilColor : coilColors) {
                toReturn.colorSelList.add(new SelOption(coilColor, coilColor));
            }
        }

        return toReturn;
    }

    @AuraEnabled
    public static ResponseWrapper searchProducts(string term) {
        
        Id parentAccountId = getParentAccountId();
        
        ResponseWrapper toReturn = new ResponseWrapper();

        // Filters
        toReturn.categories = [SELECT Title__c, Image__c, Help_URL__c, Order__c FROM Portal_Product__mdt ORDER BY Order__c];

        Schema.DescribeSObjectResult objDesc = Product2.sObjectType.getDescribe();
        List<Schema.PicklistEntry> ples;
        
        ples = objDesc.fields.getMap().get('Profile__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.profileSelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Gauge__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.gaugeSelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_1__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile1SelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_2__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile2SelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Sub_Profile_3__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.subProfile3SelList.add(new SelOption(ple));
        }
        ples = objDesc.fields.getMap().get('Color__c').getDescribe().getPicklistValues();
        for (Schema.PicklistEntry ple : ples) {
            toReturn.colorSelList.add(new SelOption(ple));
        }

        // Products
        if (term != null && term.trim() != '') {
            
            // Normal products first
            String productQuery = 'FIND :term IN ALL FIELDS RETURNING Product2 ' +
                                            '(Id, Products__c, Profile__c, Gauge__c, Sub_Profile_1__c, Sub_Profile_2__c, ' +
                                                'Sub_Profile_3__c, Color__c, Product_Specific_For_Account__c, Pricing_Terms__c, ' +
                                                'defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, ' +
                                                'defaultUnitPriceTier3__c, defaultUnitPriceTier4__c ' +
                                             'WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE ' +
                                                'AND Pricing_Terms__c != null AND IsActive = true AND ' +
                                                    '((defaultUnitPriceTier0__c != null AND defaultUnitPriceTier0__c != 0) OR ' +
                                                     '(defaultUnitPriceTier1__c != null AND defaultUnitPriceTier1__c != 0) OR ' +
                                                     '(defaultUnitPriceTier2__c != null AND defaultUnitPriceTier2__c != 0) OR ' +
                                                     '(defaultUnitPriceTier3__c != null AND defaultUnitPriceTier3__c != 0) OR ' +
                                                     '(defaultUnitPriceTier4__c != null AND defaultUnitPriceTier4__c != 0)) ' +
                                                'AND (Product_Specific_For_Account__c = null';
            if (parentAccountId != null) {
                productQuery +=                     ' OR Product_Specific_For_Account__c = :parentAccountId';
            }
            productQuery +=                     ') LIMIT 1000)';
            for (Product2 prod : (List<Product2>)Search.query(productQuery)[0]) {
                toReturn.products.add(new SimpleProductWrapper(prod));
            }


            // Additionally, let's search by coil id
            string clearanceQuery = 'SELECT Id, Product__r.Products__c, Product__r.Profile__c, Product__r.Gauge__c, Product__r.Sub_Profile_1__c, ' +
                                            'Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Color__c, ' +
                                            'Product__r.Product_Specific_For_Account__c, Product__r.Pricing_Terms__c, ' +
                                            'Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, ' +
                                            'Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c, ' +
                                            'Discount_Sales_Price__c, Clearance_Product__r.Coil_Gauge__c, Clearance_Product__r.Coil_Color_Text__c ' +
                                        'FROM Clearance_Coil_to_Products__c ' +
                                        'WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true ' +
                                            'AND Clearance_Product__r.Purchased__c = false AND Product__c != null ' +
                                            'AND Clearance_Product__r.Active__c = true AND Coil_PO_Line_Item__r.Coil_Id__c = :term';

            for (Clearance_Coil_to_Products__c cc2p : Database.query(clearanceQuery)) {
                toReturn.products.add(new SimpleProductWrapper(cc2p));
            }
        }

        return toReturn;
    }

    @AuraEnabled
    public static List<FilteredProduct> getProductsPage(List<SimpleProductWrapper> productsToExtract) {

        Set<Id> prodIds = new Set<Id>();
        Set<Id> cctpIds = new Set<Id>();
        Set<Id> cpIds = new Set<Id>();
        for (SimpleProductWrapper product : productsToExtract) {
            if (product.prodType == 'Product2') {
                prodIds.add(product.product.Id);
            }
            if (product.prodType == 'Clearance_Coil_to_Products__c') {
                cctpIds.add(product.clearanceCoil.Id);
            }
            if (product.prodType == 'Clearance_Product__c') {
                cpIds.add(product.clearanceProduct.Id);
            }
        }

        Map<Id, Product2> products = new Map<Id, Product2>();
        if (prodIds.size() > 0) {
            products = new Map<Id, Product2>([SELECT Id, Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c, Sub_Profile_3__c,
                                                    Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c, Paint_System__c, 
                                                    defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, 
                                                    defaultUnitPriceTier4__c, Punched__c, Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, 
                                                    Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c
                                                FROM Product2 WHERE Id IN :prodIds]);
        }

        Map<Id, Clearance_Coil_to_Products__c> cctps = new Map<Id, Clearance_Coil_to_Products__c>();
        if (cctpIds.size() > 0) {
            cctps = new Map<Id, Clearance_Coil_to_Products__c>([SELECT id, Clearance_Product__c, Inventory_Available__c, Product__c, Product__r.Name,
                                                                    Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description,
                                                                    Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c,
                                                                    Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c, Coil_PO_Line_Item__c,
                                                                    Product__r.Override_Date_Available__c, Clearance_Product__r.Coil_Speciality_Finish__c,
                                                                    Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Discount_Sales_Price__c,
                                                                    Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c,
                                                                    Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c,
                                                                    Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure,
                                                                    Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c,
                                                                    Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c,
                                                                    Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c,
                                                                    Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c,
                                                                    Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c,
                                                                    Coil_PO_Line_Item__r.Coil_Id__c
                                                                FROM Clearance_Coil_to_Products__c WHERE Id IN :cctpIds]);
        }

        Map<Id, Clearance_Product__c> cps = new Map<Id, Clearance_Product__c>();
        if (cpIds.size() > 0) {
            cps = new Map<Id, Clearance_Product__c>([SELECT id, Approved_for_Portal__c, ProductID__c, Length_Feet__c, Length_Inches__c,
                                                            Length_Fraction_of_an_Inch__c, Sales_Price__c,  RecordType.DeveloperName, Qty_Ordered__c,
                                                            Num_Qty_of_Pieces__c, Clearance_Item_Total__c, ProductID__r.Products__c,
                                                            Total_Weights_lbs__c, ProductID__r.Name, ProductID__r.Profile__c, Estimated_Value_in_Coil_Inventory__c,
                                                            ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                                                            ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c,
                                                            ProductID__r.Work_Order_Attachment_Required__c, ProductID__r.Requires_Roof_Pitch__c,
                                                            Discount__c,  Discount_Amt__c, ProductID__r.Paint_System__c, ProductID__r.Color__c,
                                                            ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c,
                                                            ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Material_Record_Type__c,
                                                            ProductID__r.Punched__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c,
                                                            ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c,
                                                            ProductID__r.Override_Date_Available__c, Coil_Color_Text__c, Coil_Gauge__c, Coil_Grade__c,
                                                            Coil_Paint_System__c, Coil_Speciality_Finish__c, ProductID__r.Total_LF_of_Coil_Available__c
                                                        FROM Clearance_Product__c WHERE Id IN :cpIds]);
        }

        List<FilteredProduct> toReturn = new List<FilteredProduct>();
        Map<Id, FilteredProduct> prodMap = new Map<Id, FilteredProduct>(); // Used for adding images to products
        Map<Id, List<FilteredProduct>> cctpMap = new Map<Id, List<FilteredProduct>>(); // Used for adding images to clearance products (CCTP)
        Map<Id, FilteredProduct> cpMap = new Map<Id, FilteredProduct>(); // Used for adding images to clearance products (CP)
        for (SimpleProductWrapper product : productsToExtract) {
            if (product.prodType == 'Product2') {
                FilteredProduct fp = new FilteredProduct(products.get(product.product.Id));
                toReturn.add(fp);
                prodMap.put(product.product.Id, fp);
            }
            if (product.prodType == 'Clearance_Coil_to_Products__c') {
                FilteredProduct fp = new FilteredProduct(cctps.get(product.clearanceCoil.Id));
                toReturn.add(fp);
                if (cctps.get(product.clearanceCoil.Id).Coil_PO_Line_Item__c != null) {
                    if (!cctpMap.containsKey(cctps.get(product.clearanceCoil.Id).Coil_PO_Line_Item__c)) {
                        cctpMap.put(cctps.get(product.clearanceCoil.Id).Coil_PO_Line_Item__c, new List<FilteredProduct>());
                    }
                    cctpMap.get(cctps.get(product.clearanceCoil.Id).Coil_PO_Line_Item__c).add(fp);
                }
            }
            if (product.prodType == 'Clearance_Product__c') {
                FilteredProduct fp = new FilteredProduct(cps.get(product.clearanceProduct.Id));
                toReturn.add(fp);
                cpMap.put(product.clearanceProduct.Id, fp);
            }
        }

        // Add images - not anymore at this stage, to speed up the initial load. We're loading them later in the loadImage function below
        /*if (prodMap.size() > 0) {
            for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId IN :prodMap.keySet() AND ContentDocument.Title LIKE 'MainPhoto%'
                                                    AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                if (prodMap.containsKey(cdl.LinkedEntityId)) {
                    prodMap.get(cdl.LinkedEntityId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                }
            }
        }
        if (cctpMap.size() > 0) {
            for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                            FROM ContentDocumentLink
                                            WHERE  LinkedEntityId IN :cctpMap.keySet() AND ContentDocument.Title LIKE 'Photo1'
                                                AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                if (cctpMap.containsKey(cdl.LinkedEntityId)) {
                    for (FilteredProduct fp : cctpMap.get(cdl.LinkedEntityId)) {
                        fp.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData)); 
                    }
                }
            }
        }
        if (cpMap.size() > 0) {
            for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId IN :cpMap.keySet() AND ContentDocument.Title LIKE 'Photo1'
                                                    AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                if (cpMap.containsKey(cdl.LinkedEntityId)) {
                    cpMap.get(cdl.LinkedEntityId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                }
            }
        }*/

        return toReturn;
    }

    @AuraEnabled
    public static string loadImage(Id productId) {
        try {
            String prefix = ((String)productId).substring(0, 3);
            if (prefix == Product2.sObjectType.getDescribe().getKeyPrefix()) {
                for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId = :productId AND ContentDocument.Title LIKE 'MainPhoto%'
                                                        AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                    return EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData);
                }
            }
            if (prefix == Clearance_Coil_to_Products__c.sObjectType.getDescribe().getKeyPrefix()) {
                Clearance_Coil_to_Products__c ccp = [SELECT Id, Coil_PO_Line_Item__c FROM Clearance_Coil_to_Products__c WHERE Id = :productId];
                if (ccp.Coil_PO_Line_Item__c != null) {
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE  LinkedEntityId = :ccp.Coil_PO_Line_Item__c AND ContentDocument.Title LIKE 'Photo1'
                                                        AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                        return EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData);
                    }
                }
            }
            if (prefix == Clearance_Product__c.sObjectType.getDescribe().getKeyPrefix()) {
                for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId = :productId AND ContentDocument.Title LIKE 'Photo1'
                                                        AND ContentDocument.LatestPublishedVersion.ContentSize < 300000]) {
                    return EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData);
                }
            }
            return 'Not Found';
        } catch (Exception e) {
            return 'Error';
        }
    }

    private static Id getParentAccountId() {
        Id parentAccountId;
        if (PortalController.CurrentUser.Account != null) {
            parentAccountId = PortalController.CurrentUser.Account.Id;
            if (PortalController.CurrentUser.Account.ParentId != null) {
                parentAccountId = PortalController.CurrentUser.Account.ParentId;
                if (PortalController.CurrentUser.Account.Parent.ParentId != null) {
                    parentAccountId = PortalController.CurrentUser.Account.Parent.ParentId;
                }
            }
        }
        return parentAccountId;
    }

    public class ResponseWrapper {

        @AuraEnabled
        public List<Portal_Product__mdt> categories { get; set; }
        @AuraEnabled
        public List<SelOption> profileSelList;
        @AuraEnabled
        public List<SelOption> gaugeSelList;
        @AuraEnabled
        public List<SelOption> subProfile1SelList;
        @AuraEnabled
        public List<SelOption> subProfile2SelList;
        @AuraEnabled
        public List<SelOption> subProfile3SelList;
        @AuraEnabled
        public List<SelOption> colorSelList;

        @AuraEnabled
        public List<SimpleProductWrapper> products { get; set; }

        @AuraEnabled
        public boolean hasAccountSpecificProducts { get; set; }

        public ResponseWrapper() {
            profileSelList = new List<SelOption>();
            gaugeSelList = new List<SelOption>();
            subProfile1SelList = new List<SelOption>();
            subProfile2SelList = new List<SelOption>();
            subProfile3SelList = new List<SelOption>();
            colorSelList = new List<SelOption>();

            products = new List<SimpleProductWrapper>();

            hasAccountSpecificProducts = false;
        }
    }

    public class SimpleProductWrapper {

        @AuraEnabled
        public string prodType { get; set; }

        @AuraEnabled
        public Product2 product { get; set; }

        // Clearance stuff
        @AuraEnabled
        public Clearance_Product__c clearanceProduct { get; set; }
        @AuraEnabled
        public Clearance_Coil_to_Products__c clearanceCoil { get; set; }

        private decimal priceCache = null;
        @AuraEnabled
        public decimal price {
            get {
                if (priceCache == null) {
                    
                    priceCache = 0;
                    
                    if (PortalController.CurrentUser.Account != null && product != null ) {
                        string tierValue = AccountTiers.get(product.Pricing_Terms__c);
                        switch on tierValue {
                            when 'Will Call' { priceCache = product.defaultUnitPriceTier0__c; }
                            when 'Tier 1' { priceCache = product.defaultUnitPriceTier1__c; }
                            when 'Tier 2' { priceCache = product.defaultUnitPriceTier2__c; }
                            when 'Tier 3' { priceCache = product.defaultUnitPriceTier3__c; }
                            when 'Tier 4' { priceCache = product.defaultUnitPriceTier4__c; }
                        }
                    }
                }
                return priceCache;
            }
        }

        @AuraEnabled
        public string color {
            get {
                if (prodType == 'Clearance_Coil_to_Products__c') {
                    return clearanceProduct.Coil_Color_Text__c;
                }
                if (prodType == 'Clearance_Product__c') {
                    return clearanceProduct.Coil_Color_Text__c;
                }
                return product.Color__c;
            }
        }

        @AuraEnabled
        public boolean isClearance {
            get {
                return prodType != 'Product2';
            }
        }

        @AuraEnabled
        public string gauge {
            get {
                if (prodType == 'Clearance_Coil_to_Products__c') {
                    return clearanceProduct.Coil_Gauge__c;
                }
                if (prodType == 'Clearance_Product__c') {
                    return clearanceProduct.Coil_Gauge__c;
                }
                return product.Gauge__c;
            }
        }

        @AuraEnabled
        public boolean isAccountSpecific {
            get {
                if (prodType == 'Clearance_Coil_to_Products__c') {
                    return false;
                }
                if (prodType == 'Clearance_Product__c') {
                    return false;
                }
                return product.Product_Specific_For_Account__c != null;
            }
        }

        public SimpleProductWrapper() {}

        public SimpleProductWrapper(Product2 product) {

            this.product = product;

            this.prodType = 'Product2';
        }

        public SimpleProductWrapper(Clearance_Coil_to_Products__c product) {
            
            this.product = product.Product__r;
            this.clearanceCoil = product;
            
            this.priceCache = product.Discount_Sales_Price__c;

            this.clearanceProduct = product.Clearance_Product__r;

            this.prodType = 'Clearance_Coil_to_Products__c';
        }

        public SimpleProductWrapper(Clearance_Product__c product) {

            this.priceCache = product.Sales_Price__c;
            this.product = product.ProductID__r;
            this.clearanceProduct = product;

            this.prodType = 'Clearance_Product__c';
        }
    }

    private static Map<String, String> AccountTiersCache = null;
    public static Map<String, String> AccountTiers {
        get {
            if (AccountTiersCache == null) {
                AccountTiersCache = new Map<String, String> {
                    'Accessories' => PortalController.CurrentUser.Account.pricingtier_Accessories__c,
                    'Panel' => PortalController.CurrentUser.Account.pricingTier_panel__c,
                    'Trim' => PortalController.CurrentUser.Account.pricingTier_trim__c,
                    'Custom Trim' => PortalController.CurrentUser.Account.pricingTier_customTrim__c,
                    'Purlin' => PortalController.CurrentUser.Account.pricingTier_purlin__c,
                    'Freight' => PortalController.CurrentUser.Account.pricingTier_freight__c,
                    'B-Deck' => PortalController.CurrentUser.Account.pricingTier_Bdeck__c
                };
            }
            return AccountTiersCache;
        }
    }

    public class FilteredProduct {
        @AuraEnabled
        public Product2 product { get; set; }
        @AuraEnabled
        public Clearance_Product__c clearanceProduct { get; set; }
        @AuraEnabled
        public Clearance_Coil_to_Products__c clearanceCoil { get; set; }
        @AuraEnabled
        public String cc2pId { get; set; }
        @AuraEnabled
        public String cpId { get; set; }
        @AuraEnabled
        public Decimal lfAvailable { get; set; }
        @AuraEnabled
        public string coilGauge { get; set; }
        @AuraEnabled
        public string coilGrade { get; set; }
        @AuraEnabled
        public string coilPaint { get; set; }
        @AuraEnabled
        public string coilColor { get; set; }
        @AuraEnabled
        public string coilSpeciality { get; set; }
        @AuraEnabled
        public string coilId { get; set; }
        @AuraEnabled
        public string polId { get; set; }

        @AuraEnabled
        public boolean isClearance { get; set; }
        
        
        private decimal priceCache = null;
        @AuraEnabled
        public decimal price {
            get {
                if (priceCache == null) {
                    
                    priceCache = 0;
                    
                    if (PortalController.CurrentUser.Account != null && product != null ) {
                        string tierValue = AccountTiers.get(product.Pricing_Terms__c);
                        switch on tierValue {
                            when 'Will Call' { priceCache = product.defaultUnitPriceTier0__c; }
                            when 'Tier 1' { priceCache = product.defaultUnitPriceTier1__c; }
                            when 'Tier 2' { priceCache = product.defaultUnitPriceTier2__c; }
                            when 'Tier 3' { priceCache = product.defaultUnitPriceTier3__c; }
                            when 'Tier 4' { priceCache = product.defaultUnitPriceTier4__c; }
                        }
                    }
                }
                return priceCache;
            }
        }
        
        @AuraEnabled
        public integer leadTime {
            get {
                integer leadTime = 0;
                boolean accountOverrideFound = false;
                for (Lead_Times__c lt : LeadTimes) {
                    if (lt.Account_Override__c == PortalController.CurrentUser.AccountId && lt.Product_Type__c == product.Products__c) {
                        leadTime = (integer)lt.Days__c;
                        accountOverrideFound = true;
                    }
                }
                if (!accountOverrideFound) {
                    for (Lead_Times__c lt : LeadTimes) {
                        if (product != null && product.Products__c != null && lt.Product_Type__c == product.Products__c) {
                            leadTime = (integer)lt.Days__c;
                        }
                    }
                }
                if (product != null && product.Override_Lead_Time__c == true) {
                    leadTime += Math.max(0, Date.today().daysBetween(product.Override_Date_Available__c));
                }
                return leadTime;
            }
        }
        
        @AuraEnabled
        public List<String> photos { get; set; }
        
        public FilteredProduct(Product2 product) {
            this.product = product;
            photos = new List<String>();
            this.isClearance = false;
        }
        public FilteredProduct(Clearance_Coil_to_Products__c product) {
            
            this.product = product.Product__r;
            this.clearanceCoil = product;
            this.cc2pId = product.Id;
            string tierValue = null;
            if (PortalController.CurrentUser.Account != null) {
                if (product.product__r.Pricing_Terms__c == 'Accessories') { tierValue = PortalController.CurrentUser.Account.pricingtier_Accessories__c; }
                if (product.product__r.Pricing_Terms__c == 'Panel') { tierValue = PortalController.CurrentUser.Account.pricingTier_panel__c; }
                if (product.product__r.Pricing_Terms__c == 'Trim') { tierValue = PortalController.CurrentUser.Account.pricingTier_trim__c; }
                if (product.product__r.Pricing_Terms__c == 'Custom Trim') { tierValue = PortalController.CurrentUser.Account.pricingTier_customTrim__c; }
                if (product.product__r.Pricing_Terms__c == 'Purlin') { tierValue = PortalController.CurrentUser.Account.pricingTier_purlin__c; }
                if (product.product__r.Pricing_Terms__c == 'Freight') { tierValue = PortalController.CurrentUser.Account.pricingTier_freight__c; }
                if (product.product__r.Pricing_Terms__c == 'B-Deck') { tierValue = PortalController.CurrentUser.Account.pricingTier_Bdeck__c; }
            }
            
            if (tierValue == 'Will Call') priceCache = product.product__r.defaultUnitPriceTier0__c - (product.product__r.defaultUnitPriceTier0__c * ((product.Clearance_Product__r.Discount__c != null ? product.Clearance_Product__r.Discount__c  : 0 )/100));
            if (tierValue == 'Tier 1') priceCache = product.product__r.defaultUnitPriceTier1__c - (product.product__r.defaultUnitPriceTier1__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 2') priceCache = product.product__r.defaultUnitPriceTier2__c - (product.product__r.defaultUnitPriceTier2__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 3') priceCache = product.product__r.defaultUnitPriceTier3__c - (product.product__r.defaultUnitPriceTier3__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 4') priceCache = product.product__r.defaultUnitPriceTier4__c - (product.product__r.defaultUnitPriceTier4__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c )/100));
            this.priceCache = product.Discount_Sales_Price__c;
            this.lfAvailable = product.Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c;

            this.coilGauge = product.Clearance_Product__r.Coil_Gauge__c;
            this.coilGrade = product.Clearance_Product__r.Coil_Grade__c;
            this.coilPaint = product.Clearance_Product__r.Coil_Paint_System__c;
            this.coilColor = product.Clearance_Product__r.Coil_Color_Text__c;

            this.coilId = product.Coil_PO_Line_Item__r.Coil_Id__c;
            this.polId = product.Coil_PO_Line_Item__c;
            
            this.clearanceProduct = product.Clearance_Product__r;
            this.coilSpeciality = product.Clearance_Product__r.Coil_Speciality_Finish__c;

            photos = new List<String>();
            this.isClearance = true;
        }
        public FilteredProduct(Clearance_Product__c product) {
            this.priceCache = product.Sales_Price__c;
            this.product = product.ProductID__r;
            this.cpId = product.Id;
            this.clearanceProduct = product;
            this.coilGauge = product.ProductID__r.Gauge__c;
            //this.coilGrade = product.ProductID__r.Coil_Grade__c;
            this.coilPaint = product.ProductID__r.Paint_System__c;
            this.coilColor = product.Coil_Color_Text__c;
            this.coilSpeciality = product.ProductID__r.Sub_Profile_1__c;
            this.lfAvailable = product.Estimated_Value_in_Coil_Inventory__c;
            
            photos = new List<String>();
            this.isClearance = true;
        }
        public FilteredProduct(Id productId) {
            this.product = Database.query('SELECT Id, Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c,Sub_Profile_3__c, Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c,' + 
                                          ' Paint_System__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Punched__c, ' + 
                                          ' Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c FROM Product2 WHERE Id = :productId');
            photos = new List<String>();
        }
    }

    public class SelOption {
        @AuraEnabled
        public string value { get; set; }
        @AuraEnabled
        public string label { get; set; }
        
        public SelOption(Schema.PicklistEntry ple) {
            value = ple.getValue();
            label = ple.getLabel();
        }
        
        public SelOption(string value, string label) {
            this.value = value;
            this.label = label;
        }
    }

    private static List<Lead_Times__c> LeadTimesCache = null;
    public static List<Lead_Times__c> LeadTimes {
        get {
            if (LeadTimesCache == null) {
                LeadTimesCache = [SELECT Id, Account_Override__c, Days__c, Product_Type__c FROM Lead_Times__c];
            }
            return LeadTimesCache;
        }
    }
}