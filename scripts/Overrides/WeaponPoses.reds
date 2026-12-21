module PhotoModeEx

// Weapon wrapper workaround by V13. Reproduced with Hound's sniper poses.
@addField(gameuiPhotoModeMenuController)
private let pmwfSelector: wref<PhotoModeMenuListItem>;

@addField(gameuiPhotoModeMenuController)
private let pmwfCategories: array<String>;

@addField(gameuiPhotoModeMenuController)
private let pmwfLastCategory: Int32;

@addField(gameuiPhotoModeMenuController)
private let pmwfIsCustom: Bool;

@addMethod(PhotoModeMenuListItem)
public final func PMWFSelectedCategory() -> Int32 {
    let data = this.GetData() as PhotoModeMenuListItemData;
    if !IsDefined(data) || data.attributeKey != 5u {
        return -1;
    };
    let i = this.GetSelectedOptionIndex();
    if i < 0 || i >= ArraySize(this.m_OptionSelectorValues) {
        return -1;
    };
    return this.m_OptionSelectorValues[i].optionData;
}

@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnUpdate(timeDelta: Float) -> Bool {
    let result = wrappedMethod(timeDelta);
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    if !IsDefined(player) || !IsDefined(player.pmwfPreview) {
        return result;
    };
    let preview = player.pmwfPreview;
    // Keep reading optionData for search and favorites, even at the same UI position.
    if !IsDefined(this.pmwfSelector) {
        this.pmwfSelector = this.GetMenuItem(5u);
        if !IsDefined(this.pmwfSelector) {
            if preview.pmwfCustomPose {
                preview.PMWFSetCustomPose(false);
            };
            return result;
        };
        this.pmwfCategories = TweakDBInterface.GetStringArray(t"photo_mode.character.poseCategories");
        this.pmwfLastCategory = -2;
    };
    let index = this.pmwfSelector.PMWFSelectedCategory();
    if index != this.pmwfLastCategory {
        this.pmwfLastCategory = index;
        this.pmwfIsCustom = false;
        if index >= 0 && index < ArraySize(this.pmwfCategories) {
            let id = this.pmwfCategories[index];
            this.pmwfIsCustom = StrLen(id) > 0 && NotEquals(id, "PhotoModePoseCategories.idleCategory")
                && NotEquals(id, "PhotoModePoseCategories.actionCategory")
                && NotEquals(id, "PhotoModePoseCategories.naturalCategory");
        };
    };
    // A fresh V preview can start at the same category as the previous one.
    if NotEquals(preview.pmwfCustomPose, this.pmwfIsCustom) {
        preview.PMWFSetCustomPose(this.pmwfIsCustom);
    };
    return result;
}

@addField(PlayerPuppet)
public let pmwfPreview: wref<PhotoModePlayerEntityComponent>;

@addField(PhotoModePlayerEntityComponent)
public let pmwfCustomPose: Bool;

@addField(PhotoModePlayerEntityComponent)
private let pmwfMutedWrapper: CName;

@wrapMethod(PhotoModePlayerEntityComponent)
private final func SetupInventory(isCurrentPlayerObjectCustomizable: Bool) {
    this.PMWFSetCustomPose(false);
    wrappedMethod(isCurrentPlayerObjectCustomizable);
    if this.customizable && IsDefined(this.mainPuppet) && Equals(this.currentPuppet, this.mainPuppet) {
        this.mainPuppet.pmwfPreview = this;
    };
}

@wrapMethod(PhotoModePlayerEntityComponent)
private final func ClearInventory() {
    this.PMWFSetCustomPose(false);
    let preview: wref<PhotoModePlayerEntityComponent> = this;
    if IsDefined(this.mainPuppet) && Equals(this.mainPuppet.pmwfPreview, preview) {
        this.mainPuppet.pmwfPreview = null;
    };
    wrappedMethod();
}

@addMethod(PhotoModePlayerEntityComponent)
public final func PMWFSetCustomPose(custom: Bool) {
    if Equals(custom, this.pmwfCustomPose) {
        return;
    };
    this.pmwfCustomPose = custom;
    if !IsDefined(this.fakePuppet) {
        this.pmwfMutedWrapper = n"None";
        return;
    };
    let gun = GameObject.GetRightActiveWeapon(this.fakePuppet);
    if custom && IsDefined(gun) {
        this.PMWFApplyWeaponWrapper(this.fakePuppet, gun.GetItemID());
    } else {
        if IsNameValid(this.pmwfMutedWrapper) && IsDefined(gun)
            && Equals(AIActionHelper.GetAnimWrapperNameBasedOnItemID(gun.GetItemID()), this.pmwfMutedWrapper) {
            AnimationControllerComponent.SetAnimWrapperWeight(this.fakePuppet, this.pmwfMutedWrapper, 1.0);
        };
        this.pmwfMutedWrapper = n"None";
    };
}

@wrapMethod(NPCPuppet)
protected cb func OnItemAddedToSlot(evt: ref<ItemAddedToSlot>) -> Bool {
    let result = wrappedMethod(evt);
    if evt.GetSlotID() == t"AttachmentSlots.WeaponRight" {
        let pm = this.FindComponentByName(n"PhotoModePlayerEntity") as PhotoModePlayerEntityComponent;
        if IsDefined(pm) {
            pm.PMWFApplyWeaponWrapper(this, evt.GetItemID());
        };
    };
    return result;
}

@addMethod(PhotoModePlayerEntityComponent)
public final func PMWFApplyWeaponWrapper(puppet: wref<gamePuppet>, id: ItemID) {
    if !this.pmwfCustomPose || !this.customizable || !IsDefined(this.mainPuppet) || !IsDefined(puppet)
        || !Equals(this.currentPuppet, this.mainPuppet) || !Equals(puppet, this.fakePuppet)
        || Equals(puppet, this.mainPuppet)
        || !GameInstance.GetPhotoModeSystem(puppet.GetGame()).IsPhotoModeActive() {
        return;
    };
    let record = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(id));
    if !IsDefined(record) || !IsDefined(record.ItemType()) || !WeaponObject.IsRanged(id)
        || Equals(record.ItemType().Type(), gamedataItemType.Wea_Handgun) {
        return;
    };
    let key = AIActionHelper.GetAnimWrapperNameBasedOnItemID(id);
    if !IsNameValid(key) || Equals(key, n"RangedWeapon") || Equals(key, n"MeleeWeapon")
        || Equals(key, n"WeaponRight") || Equals(key, n"WeaponLeft") {
        return;
    };
    AnimationControllerComponent.SetAnimWrapperWeight(puppet, key, 0.0);
    this.pmwfMutedWrapper = key;
}
