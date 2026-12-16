*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot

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
    Wait Until Element Is Visible    ${HUD_NAV_ITEMS}[Personagem]    timeout=30s
    Click Element    ${HUD_NAV_ITEMS}[Personagem]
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
