*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot
Resource   personagem.robot
Library    ../libraries/itens.py

*** Keywords ***
Vender itens repetidos inferiores ao equipado
    # Vende no Mercado todo item do inventário que é igual ou mais fraco que o
    # equipado no mesmo slot (mesmo tipo de item, raridade igual ou menor).
    # Ex: com uma Espada Incomum equipada, vende as Espadas Comuns e Incomuns.
    # Retorna quantos itens foram vendidos.
    &{equipados}=    Ler ícones dos itens equipados
    ${ouro_antes}=    Ler ouro do personagem
    Abrir o mercado de venda
    ${vazio}=    Status sem print    Element Should Be Visible    ${MARKET_SELL_EMPTY}
    IF    ${vazio}
        Log    Inventário sem itens para vender
        Fechar o mercado de venda
        RETURN    ${0}
    END

    @{itens}=    Ler itens do mercado de venda
    @{vender}=    Itens Para Vender    ${equipados}    ${itens}
    ${total}=    Get Length    ${vender}
    Log    ${total} de ${{len($itens)}} itens são repetidos e inferiores ou iguais ao equipado
    FOR    ${item}    IN    @{vender}
        Vender item do mercado    ${item}
    END
    Fechar o mercado de venda

    ${ouro_depois}=    Ler ouro do personagem
    Log    Vendeu ${total} itens: ouro ${ouro_antes} -> ${ouro_depois}
    IF    ${total} > 0
        Should Be True    ${ouro_depois} > ${ouro_antes}
        ...    O ouro deveria subir depois de vender ${total} itens
    END
    RETURN    ${total}

Ler ícones dos itens equipados
    # {slot: endereço do ícone}, só dos slots que têm item
    Abrir a tela do personagem
    Click Element    ${CHARACTER_TAB_EQUIPPED}
    Wait Until Page Contains Element    ${CHARACTER_TAB_EQUIPPED}.active    timeout=5s
    &{equipados}=    Create Dictionary
    FOR    ${nome}    ${slot}    IN    &{EQUIPMENT_SLOTS}
        ${imagem}=    Set Variable    css:#hud-screen .equipment-slot[data-slot="${slot}"] img
        ${tem_item}=    Status sem print    Page Should Contain Element    ${imagem}
        IF    ${tem_item}
            ${src}=    Get Element Attribute    ${imagem}    src
            Set To Dictionary    ${equipados}    ${slot}=${src}
        END
    END
    Log Dictionary    ${equipados}
    Fechar telas abertas do jogo
    RETURN    &{equipados}

Ler ouro do personagem
    Abrir a tela do personagem
    Click Element    ${CHARACTER_TAB_STATUS}
    Wait Until Element Is Visible    ${CHARACTER_GOLD}    timeout=10s
    ${ouro}=    Ler número do elemento    ${CHARACTER_GOLD}
    Fechar telas abertas do jogo
    RETURN    ${ouro}

Abrir o mercado de venda
    Abrir no menu do jogo    Cidade    ${MARKET_SELL_OPTION}
    Wait Until Element Is Visible    ${MARKET_SELL_OPTION}    timeout=10s
    Click Element    ${MARKET_SELL_OPTION}
    Wait Until Element Is Visible    ${MARKET_SELL_WINDOW}    timeout=10s

Ler itens do mercado de venda
    # Lista de {uid, nome, src} de cada item à venda
    @{botoes}=    Get WebElements    ${MARKET_SELL_ITEMS}
    @{itens}=    Create List
    FOR    ${botao}    IN    @{botoes}
        ${uid}=    Call Method    ${botao}    get_attribute    data-uid
        ${imagem}=    Call Method    ${botao}    find_element    css selector    img
        ${src}=    Call Method    ${imagem}    get_attribute    src
        ${nome}=    Call Method    ${imagem}    get_attribute    alt
        &{item}=    Create Dictionary    uid=${uid}    nome=${nome}    src=${src}
        Append To List    ${itens}    ${item}
    END
    RETURN    @{itens}

Vender item do mercado
    [Arguments]    ${item}
    ${locator}=    Set Variable    css:#hud-screen .market-item[data-uid="${item}[uid]"]
    Wait Until Element Is Visible    ${locator}    timeout=10s
    Click Element    ${locator}
    Wait Until Page Contains Element    ${locator}.selected    timeout=5s
    Click Element    ${MARKET_SELL_BUTTON}
    Wait Until Element Contains    ${GAME_TOAST}    vendid    timeout=10s
    Log    ${item}[nome] (${item}[raridade]): vendido
    Wait Until Page Does Not Contain Element    ${locator}    timeout=10s

Fechar o mercado de venda
    Click Element    ${MARKET_CLOSE}
    Wait Until Element Is Not Visible    ${MARKET_SELL_WINDOW}    timeout=10s
