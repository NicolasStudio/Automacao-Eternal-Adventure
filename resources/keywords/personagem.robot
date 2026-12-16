*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot

*** Keywords ***
Identificar o personagem
    # Lê o estado do personagem na tela Personagem e guarda em ${PERSONAGEM}:
    # nivel, ouro, vida_atual, vida_maxima, vida_percentual,
    # equipados (item por espaço, ou None) e inventario (quantidade por aba)
    Abrir a tela do personagem

    # Aba Status: nível, ouro e vida
    Click Element    ${CHARACTER_TAB_STATUS}
    Wait Until Element Is Visible    ${CHARACTER_LEVEL}    timeout=10s
    ${nivel}=    Ler número do elemento    ${CHARACTER_LEVEL}
    ${ouro}=    Ler número do elemento    ${CHARACTER_GOLD}
    ${texto_vida}=    Get Text    ${CHARACTER_HP_TEXT}
    ${vida_atual}    ${vida_maxima}=    Evaluate    [int(v) for v in $texto_vida.split("/")]
    ${vida_percentual}=    Evaluate    round($vida_atual * 100 / $vida_maxima)

    # Aba Equipados: o que está em cada espaço e o que tem no inventário
    Click Element    ${CHARACTER_TAB_EQUIPPED}
    ${equipados}=    Ler itens equipados
    ${inventario}=    Contar itens do inventário

    &{personagem}=    Create Dictionary
    ...    nivel=${nivel}
    ...    ouro=${ouro}
    ...    vida_atual=${vida_atual}
    ...    vida_maxima=${vida_maxima}
    ...    vida_percentual=${vida_percentual}
    ...    equipados=${equipados}
    ...    inventario=${inventario}
    Set Test Variable    ${PERSONAGEM}    ${personagem}
    Log Dictionary    ${personagem}
    RETURN    ${personagem}

Abrir a tela do personagem
    Abrir no menu do jogo    Personagem    ${CHARACTER_TAB_STATUS}
    Wait Until Element Is Visible    ${CHARACTER_TAB_STATUS}    timeout=10s

Ler número do elemento
    [Arguments]    ${locator}
    # "Nível: 12" -> 12 | "Ouro: 1.000.000" -> 1000000
    ${texto}=    Get Text    ${locator}
    ${numero}=    Evaluate    int(re.sub(r"\\D", "", $texto))    modules=re
    RETURN    ${numero}

Ler itens equipados
    &{equipados}=    Create Dictionary
    FOR    ${nome}    ${slot}    IN    &{EQUIPMENT_SLOTS}
        ${locator}=    Set Variable    css:#hud-screen .equipment-slot[data-slot="${slot}"] .equipment-item
        Wait Until Element Is Visible    ${locator}    timeout=10s
        ${item}=    Get Text    ${locator}
        IF    $item.strip().lower() == "nenhum"
            ${item}=    Set Variable    ${None}
        END
        Set To Dictionary    ${equipados}    ${nome}=${item}
    END
    RETURN    ${equipados}

Contar itens do inventário
    &{inventario}=    Create Dictionary
    FOR    ${nome}    ${aba}    IN    &{INVENTORY_TABS}
        ${locator}=    Set Variable    css:#hud-screen .inventory-tab[data-tab="${aba}"]
        Wait Until Element Is Visible    ${locator}    timeout=10s
        Click Element    ${locator}
        # A grade é redesenhada ao trocar de aba: espera a aba ficar ativa
        Wait Until Page Contains Element    ${locator}.active    timeout=5s
        ${quantidade}=    Get Element Count    ${INVENTORY_ITEM}
        Set To Dictionary    ${inventario}    ${nome}=${quantidade}
    END
    RETURN    ${inventario}

Equipar itens do inventário
    # Precisa estar na tela Personagem. Para cada espaço vazio, tenta os
    # itens daquele tipo no inventário até um equipar (o jogo recusa item
    # de nível maior ou de outra classe). Retorna quantos itens equipou.
    Click Element    ${CHARACTER_TAB_EQUIPPED}
    ${equipados}=    Set Variable    ${0}
    FOR    ${nome}    ${slot}    IN    &{EQUIPMENT_SLOTS}
        ${espaco}=    Set Variable    css:#hud-screen .equipment-slot[data-slot="${slot}"] .equipment-item
        Wait Until Element Is Visible    ${espaco}    timeout=10s
        ${atual}=    Get Text    ${espaco}
        IF    $atual.strip().lower() != "nenhum"    CONTINUE

        # Anel e amuleto dividem a aba Acessórios: separa pelo nome do item
        ${aba}=    Set Variable If    $slot in ("ring", "amulet")    accessory    ${slot}
        ${filtro}=    Set Variable If
        ...    $slot == "ring"      [img[starts-with(@alt,"Anel")]]
        ...    $slot == "amulet"    [img[starts-with(@alt,"Amuleto")]]
        ...    ${EMPTY}
        ${itens}=    Set Variable    //*[@id="hud-screen"]//div[contains(@class,"inventory-slot") and contains(@class,"has-item")]${filtro}

        ${locator_aba}=    Set Variable    css:#hud-screen .inventory-tab[data-tab="${aba}"]
        Click Element    ${locator_aba}
        Wait Until Page Contains Element    ${locator_aba}.active    timeout=5s
        ${quantidade}=    Get Element Count    xpath:${itens}
        FOR    ${i}    IN RANGE    1    ${quantidade + 1}
            Click Element    xpath:(${itens})[${i}]
            ${pode}=    Status sem print    Element Should Be Enabled    ${EQUIP_BUTTON}
            IF    not ${pode}    CONTINUE
            Click Element    ${EQUIP_BUTTON}
            Sleep    0.5s
            ${atual}=    Get Text    ${espaco}
            IF    $atual.strip().lower() != "nenhum"
                Log    Equipou ${atual} em ${nome}
                ${equipados}=    Evaluate    ${equipados} + 1
                BREAK
            END
            # Não equipou (nível ou classe): a grade redesenha, volta para a aba
            Click Element    ${locator_aba}
            Wait Until Page Contains Element    ${locator_aba}.active    timeout=5s
        END
    END
    Log    Itens equipados agora: ${equipados}
    RETURN    ${equipados}
