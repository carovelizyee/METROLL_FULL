trigger SendPortalUserInviteToAccountOwner on User (after insert) {
    if(trigger.isAfter){
        SendPortalUserInviteToAccountOwnerHand.stampPortalUserCreation(Trigger.new);
        SendPortalUserInviteToAccountOwnerHand.checkUser(Trigger.New);
    }
}