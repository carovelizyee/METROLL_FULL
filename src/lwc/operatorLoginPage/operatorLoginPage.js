import { LightningElement, track } from 'lwc';

export default class OperatorLoginPage extends LightningElement {

    showPassword = false;
    @track fieldValidation = {password: false, passwordValue: '', username: false, usernameValue: ''};

    handleShowPassword(event) {
        this.showPassword = !this.showPassword;
    }

    handelUserNameChange(event) { 
        this.fieldValidation.usernameValue = event.target.value;
        this.fieldValidation.username = true;
        if(event.target.value === '') this.fieldValidation.username = false;
    }

    handlePasswordChange(event) {
        this.fieldValidation.passwordValue = event.target.value;
        this.fieldValidation.password = true;
        if(event.target.value === '') this.fieldValidation.password = false;
    }

    handleSignInClick(event) {
        this.dispatchEvent(
            new CustomEvent("signin", {
                detail: {
                    password: this.fieldValidation.passwordValue,
                    username: this.fieldValidation.usernameValue
                },
                bubbles: true,
                composed: true
            })
        );
    }

    get getPasswordFieldType() {
        let type = 'password';
        if(this.showPassword) type = 'text';
        return type;
    }

    get enableButtom() {
        return this.fieldValidation.username && this.fieldValidation.password;
    }
}