import { LightningElement, api } from 'lwc';

export default class MachineViewList extends LightningElement {

    @api machines;
    @api initConfig;
    @api isOperator;
    
    value = sessionStorage.getItem('filter') ? sessionStorage.getItem('filter') : 'Today' ;

    get options() {
        return [
            { label: 'Yesterday', value: 'Yesterday' },
            { label: 'Today', value: 'Today' },
            { label: 'Tomorrow', value: 'Tomorrow' }
        ];
    }

    handleChange(event) {
        this.value = event.target.value;
        this.dispatchEvent(
            new CustomEvent("changedaytype", {
                detail: {
                    type: event.target.value
                },
                bubbles: true,
                composed: true
            })
        );
    }

    hadleSortByMachine(event) {
        this.dispatchEvent(
            new CustomEvent("sortmachine", {
                detail: {
                    id: event.target.dataset.id
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleLogOut(event) {
        this.dispatchEvent(
            new CustomEvent("logout", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    get showLogOut() {
        return sessionStorage.getItem('operatorId') ? true : false;
    }
}