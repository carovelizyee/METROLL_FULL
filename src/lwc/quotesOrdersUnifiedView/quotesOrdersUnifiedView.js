/**
 * Created by cveli on 5/8/2025.
 */

import {LightningElement, track, wire} from 'lwc';
import getActiveUsers from '@salesforce/apex/quotesOrdersUnifiedView.getActiveUsers';
import getAccountSummary from '@salesforce/apex/quotesOrdersUnifiedView.getAccountSummary';

export default class QuotesOrdersUnifiedView extends LightningElement {


    //@track selectedOwner = userId;
    //@track selectedOwner = '005VJ000000jR2TYAU'; //alma barajas
    @track selectedOwner;
    @track selectedOwnerName = '';
    @track selectedPeriod = 'Month';
    @track selectedDatePeriod = 'thisMonth';
    @track startDate;
    @track endDate;
    @track ownerOptions = [];
    @track periodOptions = [
        { label: 'Per Year', value: 'Year' },
        { label: 'Per Quarter', value: 'Quarter' },
        { label: 'Per Month', value: 'Month' },
        { label: 'Per Week', value: 'Week' }
    ];
    @track filteredData = false;
    @track dateBoxes;
    @track accountsSummary;
    @track accountsSummaryWithCombinedData;
    @track allAccountsSummaryWithCombinedData;
    @track sortField = 'quotes'; // Default sort field
    @track sortDirection = 'asc'; // Default sort direction
    @track showAccountsWithNoQuotes = false;
    @track showAccountsWithNoOrders = false;

    @track minQuoteAmount = null;
    @track maxQuoteAmount = null;
    @track minOrderAmount = null;
    @track maxOrderAmount = null;

    activeSections = ['FirstSection'];
    thirdSectionTitle = 'Overview';
    datePeriodOptions = [
        { label: 'Last Year', value: 'lastYear' },
        { label: 'This Year', value: 'thisYear' },
        { label: 'This Month', value: 'thisMonth' },
        { label: 'Last Month', value: 'lastMonth' },
        { label: 'This Week', value: 'thisWeek' },
        { label: 'Last Week', value: 'lastWeek' },
        { label: 'This Quarter', value: 'thisQuarter' },
        { label: 'Last Quarter', value: 'lastQuarter' }
    ];

    //tree grid variables
    gridColumns;
    gridData;
    @track treeGridSortBy = 'accountOrContact';
    @track treeGridSortDirection = 'asc';


    // Fetch active users for Account Owner dropdown
    @wire(getActiveUsers)
    wiredUsers({ error, data }) {
        if (data) {
            console.log('getting data');
            //this.startDate = new Date(new Date().getFullYear(), new Date().getMonth(), 1).toISOString().split('T')[0];
            //this.startDate = new Date(new Date().getFullYear(), 0, 1).toISOString().split('T')[0];
            //this.endDate =  new Date(new Date().getFullYear(), new Date().getMonth() + 1, 0).toISOString().split('T')[0];
            this.ownerOptions = data.map(user => ({
                label: user.Name,
                value: user.Id
            }));

        } else if (error) {
            console.error('Error fetching users:', error);
        }
    }


    connectedCallback() {
        this.setDateRange('thisMonth'); // Default to this month
        /*let start, end;
        const today = new Date();
        start = new Date(today.getFullYear() , 0, 1);
        end = new Date(today.getFullYear() , 0, 31);
        this.startDate = start.toISOString().split('T')[0];
        this.endDate = end.toISOString().split('T')[0];*/
    }

    handleDatePeriodChange(event) {
        this.selectedDatePeriod = event.target.value;
        this.setDateRange(this.selectedDatePeriod);
    }

    setDateRange(period) {
        const today = new Date();
        let start, end;

        switch (period) {
            case 'lastYear':
                start = new Date(today.getFullYear() - 1, 0, 1);
                end = new Date(today.getFullYear() - 1, 11, 31);
                break;
            case 'thisYear':
                start = new Date(today.getFullYear(), 0, 1);
                end = new Date(today.getFullYear(), 11, 31);
                break;
            case 'thisMonth':
                start = new Date(today.getFullYear(), today.getMonth(), 1);
                end = new Date(today.getFullYear(), today.getMonth() + 1, 0);
                break;
            case 'lastMonth':
                start = new Date(today.getFullYear(), today.getMonth() - 1, 1);
                end = new Date(today.getFullYear(), today.getMonth(), 0);
                break;
            case 'thisWeek':
                const startOfWeek = today.getDate() - today.getDay();
                start = new Date(today.setDate(startOfWeek));
                end = new Date(today.setDate(startOfWeek + 6));
                break;
            case 'lastWeek':
                const startOfLastWeek = today.getDate() - today.getDay() - 7;
                start = new Date(today.setDate(startOfLastWeek));
                end = new Date(today.setDate(startOfLastWeek + 6));
                break;
            case 'thisQuarter':
                const currentQuarter = Math.floor(today.getMonth() / 3);
                start = new Date(today.getFullYear(), currentQuarter * 3, 1);
                end = new Date(today.getFullYear(), currentQuarter * 3 + 3, 0);
                break;
            case 'lastQuarter':
                const lastQuarter = Math.floor(today.getMonth() / 3) - 1;
                const lastQuarterYear = lastQuarter < 0 ? today.getFullYear() - 1 : today.getFullYear();
                start = new Date(lastQuarterYear, (lastQuarter + 4) % 4 * 3, 1);
                end = new Date(lastQuarterYear, (lastQuarter + 4) % 4 * 3 + 3, 0);
                break;
        }

        this.startDate = start.toISOString().split('T')[0];
        this.endDate = end.toISOString().split('T')[0];
    }

    handleSectionToggle(event) {
        this.activeSections = event.detail.openSections;
    }

    handleSortAccount(event) {
        const field = event.target.dataset.field; // e.g., 'quotes', 'orders', or 'accountName'
        const column = event.target.dataset.column; // e.g., 'Q1', 'Mar'

        if (this.sortField === field && this.sortColumn === column) {
            // Toggle sort direction
            this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        } else {
            // Set new sort field, column, and default direction
            this.sortField = field;
            this.sortColumn = column;
            this.sortDirection = 'asc';
        }

        // Use the sortAccounts method
        this.accountsSummaryWithCombinedData = this.sortAccounts(field, column);
    }

    sortAccounts(field, column) {
        return [...this.accountsSummaryWithCombinedData].sort((a, b) => {
            if (field === 'accountName') {
                // Sort alphabetically by account name
                const aName = a.accountName.toLowerCase();
                const bName = b.accountName.toLowerCase();
                return this.sortDirection === 'asc' ? aName.localeCompare(bName) : bName.localeCompare(aName);
            } else {
                // Sort by numeric field (quotes or orders)
                const aValue = parseFloat(a[field][column] || 0);
                const bValue = parseFloat(b[field][column] || 0);
                return this.sortDirection === 'asc' ? aValue - bValue : bValue - aValue;
            }
        });
    }

    handleSort(event) {
        console.log('handleSort');
        const field = event.target.dataset.field; // e.g., 'quotes' or 'orders'
        const column = event.target.dataset.column; // e.g., 'Q1', 'Mar'
        console.log('field: ' + field);
        console.log('column: ' + column);

        if (this.sortField === field && this.sortColumn === column) {
            // Toggle sort direction
            this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        } else {
            // Set new sort field, column, and default direction
            this.sortField = field;
            this.sortColumn = column;
            this.sortDirection = 'asc';
        }

        // Sort accountsSummaryWithCombinedData
        let sortedData = [...this.accountsSummaryWithCombinedData].sort((a, b) => {
            const aValue = parseFloat(a[field][column] || 0);
            const bValue = parseFloat(b[field][column] || 0);

            return this.sortDirection === 'asc' ? aValue - bValue : bValue - aValue;
        });

        // Reassign the sorted data to trigger reactivity
        this.accountsSummaryWithCombinedData = sortedData;
    }

    handleTreeGridHeaderAction(event) {
        const { action, columnDefinition } = event.detail;
        if (columnDefinition.fieldName === 'accountOrContact') {
            let direction = action.name === 'sort_asc' ? 'asc' : 'desc';
            this.treeGridSortBy = columnDefinition.fieldName;
            this.treeGridSortDirection = direction;
            this.gridData = [...this.gridData].sort((a, b) => {
                const aVal = (a.accountOrContact || '').toLowerCase();
                const bVal = (b.accountOrContact || '').toLowerCase();
                return direction === 'asc' ? aVal.localeCompare(bVal) : bVal.localeCompare(aVal);
            });
        }
    }

    handleApplyFilters() {
        // Validate inputs
        if (!this.selectedOwner) {
            this.showToast('Error', 'Please select an Account Owner', 'error');
            return;
        }
        if (!this.selectedPeriod) {
            this.showToast('Error', 'Please select a Date Period', 'error');
            return;
        }
        if (!this.startDate || !this.endDate) {
            this.showToast('Error', 'Please select both Start and End Dates', 'error');
            return;
        }
        if (this.startDate > this.endDate) {
            this.showToast('Error', 'Start Date must be before End Date', 'error');
            return;
        }

        this.filteredData = true;


        getAccountSummary({ startDate: this.startDate, endDate : this.endDate, userId: this.selectedOwner, dateView: this.selectedPeriod })
            .then(result => {
                if (result) {
                    this.activeSections = ['SecondSection', 'ThirdSection'];
                    this.thirdSectionTitle = this.getAppliedFiltersText();
                    console.log('result');
                    console.log(result);
                    console.log(JSON.stringify(result));
                    this.dateBoxes = JSON.parse(JSON.stringify(result.dateBoxes));
                    console.log('this.dateBoxes');
                    console.log(JSON.stringify(this.dateBoxes));
                    console.log(this.dateBoxes.length);
                    this.accountsSummary = JSON.parse(JSON.stringify(result.accountSummaries));
                    console.log('this.accountsSummary');
                    console.log(this.accountsSummary);
                    console.log(JSON.stringify(this.accountsSummary));
                    this.formatLists();
                    this.allAccountsSummaryWithCombinedData = this.accountsSummary.map(account => {
                        const combinedData = account.formattedQuoteList.map((quote, index) => ({
                            quote,
                            order: account.formattedOrderList[index],
                            quoteCount : account.formattedCountQuoteList[index],
                            orderCount: account.formattedCountOrderList[index]
                        }));
                        return { ...account, combinedData };
                    });
                    this.accountsSummaryWithCombinedData = [...this.allAccountsSummaryWithCombinedData];

                    this.gridColumns = [
                        { type: 'text', fieldName: 'accountOrContact', label: 'Account / Contact', initialWidth: 300, cellAttributes: {

                                class: 'slds-tree__item account-name'
                            }, },
                        ...this.dateBoxes.flatMap(dateBox => [
                            {
                                label: `${dateBox.name} Quotes`,
                                fieldName: `quotes_${dateBox.name}`,
                                type: 'number'
                            },
                            {
                                label: `${dateBox.name} Orders`,
                                fieldName: `orders_${dateBox.name}`,
                                type: 'number'
                            }

                        ])
                    ];

                    this.createGridData()


                } else {
                    this.showToast('Error', 'No data found for the selected filters', 'error');
                }
            })
            .catch(error => {
                console.error(error);
            });
    }

     createGridData() {
         this.gridData = this.accountsSummaryWithCombinedData.map(account => {
             const parentRow = {
                 name: account.accountId,
                 accountOrContact: account.accountName
             };
             this.dateBoxes.forEach(dateBox => {
                 parentRow[`orders_${dateBox.name}`] = account.orders[dateBox.name] || 0;
                 parentRow[`quotes_${dateBox.name}`] = account.quotes[dateBox.name] || 0;
             });

             // Collect all unique contact names from contactNames and quotesByContactByDateBox
             const contactNameSet = new Set(Object.values(account.contactNames));
             this.dateBoxes.forEach(dateBox => {
                 const quotesContacts = account.quotesByContactByDateBox[dateBox.name] || {};
                 Object.keys(quotesContacts).forEach(name => contactNameSet.add(name));
             });

             // Sort contact names alphabetically
             const sortedContactNames = Array.from(contactNameSet).sort((a, b) => a.localeCompare(b));

             parentRow._children = sortedContactNames.map(contactName => {
                 const contactId = Object.entries(account.contactNames).find(([, name]) => name === contactName)?.[0] || contactName;
                 const childRow = {
                     name: contactId,
                     accountOrContact: contactName
                 };
                 this.dateBoxes.forEach(dateBox => {
                     childRow[`orders_${dateBox.name}`] =
                         (account.ordersByContactByDateBox[dateBox.name] &&
                             account.ordersByContactByDateBox[dateBox.name][contactName]) || 0;
                     childRow[`quotes_${dateBox.name}`] =
                         (account.quotesByContactByDateBox[dateBox.name] &&
                             account.quotesByContactByDateBox[dateBox.name][contactName]) || 0;
                 });
                 return childRow;
             });

             return parentRow;
         });
     }

    handleOwnerChange(event) {
        this.selectedOwner = event.detail.value;

        const owner = this.ownerOptions.find(option => option.value === this.selectedOwner);
        this.selectedOwnerName = owner ? owner.label : null;
        console.log(this.selectedOwner);
        console.log(this.selectedOwnerName);
    }

    handlePeriodChange(event) {
        this.selectedPeriod = event.detail.value;
    }

    handleStartDateChange(event) {
        console.log('Start Date:', event.detail.value);
        this.startDate = event.detail.value;
        console.log(this.startDate);
    }

    handleEndDateChange(event) {
        this.endDate = event.detail.value;
    }

    formatLists() {
        for (let account of this.accountsSummary) {
            account.formattedOrderList = account.orderList.map(order =>
                new Intl.NumberFormat('en-US', {
                    style: 'currency',
                    currency: 'USD',
                    minimumFractionDigits: 2 // Change from 4 to 2
                }).format(order || 0.00)
            );
            account.formattedQuoteList = account.quoteList.map(quote =>
                new Intl.NumberFormat('en-US', {
                    style: 'currency',
                    currency: 'USD',
                    minimumFractionDigits: 2
                }).format(quote || 0.00)
            );
            account.formattedCountQuoteList = account.quoteCountList.map(quoteCount =>
                new Intl.NumberFormat('en-US', {
                    style: 'decimal',
                    currency: 'USD',
                    minimumFractionDigits: 0
                }).format(quoteCount || 0)
            );
            account.formattedCountOrderList = account.orderCountList.map(orderCount =>
                new Intl.NumberFormat('en-US', {
                    style: 'decimal',
                    currency: 'USD',
                    minimumFractionDigits: 0
                }).format(orderCount || 0)
            );
        }

        for (let datebox of this.dateBoxes) {
            datebox.totalQuotes = new Intl.NumberFormat('en-US', {
                                        style: 'currency',
                                        currency: 'USD',
                                        minimumFractionDigits: 2
                                    }).format(datebox.totalQuotes || 0.00);
            datebox.totalOrders = new Intl.NumberFormat('en-US', {
                style: 'currency',
                currency: 'USD',
                minimumFractionDigits: 2
            }).format(datebox.totalOrders || 0.00);

        }
    }

    showToast(title, message, variant) {
        window.alert(message);
        //Because they are in classic, toast doesn't work
        /*const event = new ShowToastEvent({
            title,
            message,
            variant
        });
        this.dispatchEvent(event);*/
    }

    getAppliedFiltersText() {
        if (!this.filteredData) {
            return 'Overview for: []';
        }
        else{

            const owner = 'Overview for ' + this.selectedOwnerName;
            const period = ' View by ' + this.selectedPeriod;
            const from = ' From: ' + this.startDate + ' To: ' + this.endDate;

            // Join non-empty filter parts with spaces
            return [owner, period, from].filter(part => part !== '');
        }
    }

    filterAccounts() {
        let filtered = [...this.allAccountsSummaryWithCombinedData];

        if (this.showAccountsWithNoQuotes) {
            filtered = filtered.filter(account =>
                account.quoteList.every(q => parseFloat(q) === 0)
            );
        }
        if (this.showAccountsWithNoOrders) {
            filtered = filtered.filter(account =>
                account.orderList.every(o => parseFloat(o) === 0)
            );
        }

        // Amount filtering only if exactly one dateBox
        if (this.dateBoxes && this.dateBoxes.length === 1) {
            const idx = 0; // Only one dateBox, so index is 0

            if (this.minQuoteAmount !== null) {
                filtered = filtered.filter(account =>
                    parseFloat(account.quoteList[idx]) >= this.minQuoteAmount
                );
            }
            if (this.maxQuoteAmount !== null) {
                filtered = filtered.filter(account =>
                    parseFloat(account.quoteList[idx]) <= this.maxQuoteAmount
                );
            }
            if (this.minOrderAmount !== null) {
                filtered = filtered.filter(account =>
                    parseFloat(account.orderList[idx]) >= this.minOrderAmount
                );
            }
            if (this.maxOrderAmount !== null) {
                filtered = filtered.filter(account =>
                    parseFloat(account.orderList[idx]) <= this.maxOrderAmount
                );
            }
        }

        this.accountsSummaryWithCombinedData = filtered;
        this.sortAccounts(this.sortField, this.sortColumn);
        console.log(JSON.stringify(this.dateBoxes));
        if (this.dateBoxes && this.accountsSummaryWithCombinedData) {
            this.dateBoxes.forEach((dateBox, idx) => {
                let totalQuotes = 0;
                let totalOrders = 0;
                let totalQuotesCount = 0;
                let totalOrdersCount = 0;

                this.accountsSummaryWithCombinedData.forEach(account => {
                    totalQuotes += parseFloat(account.quoteList[idx] || 0);
                    totalOrders += parseFloat(account.orderList[idx] || 0);
                    totalQuotesCount += parseInt(account.quoteCountList[idx] || 0, 10);
                    totalOrdersCount += parseInt(account.orderCountList[idx] || 0, 10);
                });

                dateBox.totalQuotes = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', minimumFractionDigits: 2 }).format(totalQuotes || 0.00);
                dateBox.totalOrders = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', minimumFractionDigits: 2 }).format(totalOrders || 0.00);
                dateBox.totalQuotesCount = totalQuotesCount;
                dateBox.totalOrdersCount = totalOrdersCount;
            });
        }

        this.createGridData();
    }


    handleMinQuoteChange(event) {
        this.minQuoteAmount = event.target.value ? parseFloat(event.target.value) : null;
        this.filterAccounts();
    }
    handleMaxQuoteChange(event) {
        this.maxQuoteAmount = event.target.value ? parseFloat(event.target.value) : null;
        this.filterAccounts();
    }
    handleMinOrderChange(event) {
        this.minOrderAmount = event.target.value ? parseFloat(event.target.value) : null;
        this.filterAccounts();
    }
    handleMaxOrderChange(event) {
        this.maxOrderAmount = event.target.value ? parseFloat(event.target.value) : null;
        this.filterAccounts();
    }

// Checkbox handlers
    handleShowAccountsWithNoQuotesChange(event) {
        this.showAccountsWithNoQuotes = event.target.checked;
        this.filterAccounts();
    }

    handleShowAccountsWithNoOrdersChange(event) {
        this.showAccountsWithNoOrders = event.target.checked;
        this.filterAccounts();
    }

    applyAdvancedFilters() {
        // Existing filter logic

        // Include the new checkbox filters
        if (this.showAccountsWithNoQuotes) {
            // Filter logic to include accounts with no quotes
            // For example: this.filteredAccounts = this.filteredAccounts.filter(account =>
            //    account.quoteList.every(amount => amount === 0 || amount === null));
        }

        if (this.showAccountsWithNoOrders) {
            // Filter logic to include accounts with no orders
            // For example: this.filteredAccounts = this.filteredAccounts.filter(account =>
            //    account.orderList.every(amount => amount === 0 || amount === null));
        }

        // Rest of your filtering logic
    }
    get isAmountInputsDisabled() {
        return !this.dateBoxes || this.dateBoxes.length !== 1;
    }


}