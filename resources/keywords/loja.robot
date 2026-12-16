*** Settings ***
Resource   ../settings/settings.robot
Resource   ../variables/variables.robot
Resource   basics_keywords.robot
Resource   personagem.robot

*** Keywords ***
Comprar poção pequena
    [Arguments]    ${quantidade}=10
    Comprar item da loja    pocao_pequena    ${quantidade}

Comprar item da loja
    [Arguments]    ${item}    ${quantidade}=1
    # ${item} é uma chave de &{MARKET_ITEMS} (ex: pocao_pequena)
    ${aba}    ${item_id}=    Evaluate    $MARKET_ITEMS[$item].split(":")
    Abrir a loja
    Selecionar item da loja    ${aba}    ${item_id}

    ${tem_quantidade}=    Status sem print
    ...    Element Should Be Visible    ${MARKET_QTY_INPUT}
    IF    ${tem_quantidade}
        Informar a quantidade    ${quantidade}
    ELSE
        Log    Item não acumula: a loja compra 1 unidade
        ${quantidade}=    Set Variable    1
    END

    ${ouro_antes}=    Ler número do elemento    ${MARKET_GOLD}
    ${preco}=    Ler número do elemento    ${MARKET_PRICE}
    ${habilitado}=    Status sem print    Element Should Be Enabled    ${MARKET_BUY_BUTTON}
    IF    not ${habilitado}
        Fail    Botão Comprar desabilitado: preço ${preco}, ouro ${ouro_antes}
    END
    Click Element    ${MARKET_BUY_BUTTON}

    # Confirmação da compra e desconto do ouro
    Wait Until Element Contains    ${GAME_TOAST}    comprad    timeout=10s
    ${aviso}=    Get Text    ${GAME_TOAST}
    Log    ${aviso}
    ${ouro_depois}=    Ler número do elemento    ${MARKET_GOLD}
    ${ouro_esperado}=    Evaluate    ${ouro_antes} - ${preco}
    Should Be Equal As Integers    ${ouro_depois}    ${ouro_esperado}
    ...    O ouro deveria cair de ${ouro_antes} para ${ouro_esperado} (preço ${preco}), mas ficou ${ouro_depois}
    Log    Comprou ${quantidade}x ${item} por ${preco} de ouro (${ouro_antes} -> ${ouro_depois})
    Fechar a loja

Abrir a loja
    Abrir no menu do jogo    Cidade    ${MARKET_BUY_OPTION}
    Wait Until Element Is Visible    ${MARKET_BUY_OPTION}    timeout=10s
    Click Element    ${MARKET_BUY_OPTION}

Selecionar item da loja
    [Arguments]    ${aba}    ${item_id}
    ${locator_aba}=    Set Variable    css:#hud-screen .market-buy-tab[data-tab="${aba}"]
    Wait Until Element Is Visible    ${locator_aba}    timeout=10s
    Click Element    ${locator_aba}
    Wait Until Page Contains Element    ${locator_aba}.active    timeout=5s
    # A loja só libera itens depois que o personagem vence uma dungeon
    ${loja_vazia}=    Status sem print    Element Should Be Visible    ${MARKET_EMPTY}
    IF    ${loja_vazia}
        Skip    Loja sem itens na aba "${aba}": o personagem ainda não venceu nenhuma dungeon
    END
    ${locator_item}=    Set Variable    css:#hud-screen .market-buy-slot[data-id="${item_id}"]
    Wait Until Element Is Visible    ${locator_item}    timeout=10s
    Click Element    ${locator_item}
    Wait Until Page Contains Element    ${locator_item}.selected    timeout=5s

Informar a quantidade
    [Arguments]    ${quantidade}
    # Clear Element Text não limpa esse campo (fica o "1" e vira 110):
    # seleciona tudo e apaga, como o jogador faria
    Click Element    ${MARKET_QTY_INPUT}
    Press Keys    ${MARKET_QTY_INPUT}    CTRL+a    BACKSPACE
    Input Text    ${MARKET_QTY_INPUT}    ${quantidade}    clear=False
    # Sair do campo confirma o valor (o jogo limita entre 1 e 999)
    Press Keys    ${MARKET_QTY_INPUT}    TAB
    ${valor}=    Get Value    ${MARKET_QTY_INPUT}
    Should Be Equal As Integers    ${valor}    ${quantidade}

Fechar a loja
    Click Element    ${MARKET_CLOSE}
    Wait Until Element Is Not Visible    ${MARKET_BUY_BUTTON}    timeout=10s

Contar poções pequenas no inventário
    # Lê a quantidade no quadradinho da Poção Pequena (tela Personagem > Itens)
    Abrir a tela do personagem
    Click Element    ${CHARACTER_TAB_STATUS}
    Click Element    ${INVENTORY_TAB_ITEMS}
    Wait Until Page Contains Element    ${INVENTORY_TAB_ITEMS}.active    timeout=5s
    ${slot}=    Set Variable    xpath://*[@id="hud-screen"]//div[contains(@class,"inventory-slot")][img[@alt="Poção Pequena"]]
    ${existe}=    Status sem print    Page Should Contain Element    ${slot}
    IF    not ${existe}    RETURN    ${0}
    ${tem_numero}=    Status sem print
    ...    Page Should Contain Element    ${slot}//span[contains(@class,"inventory-quantity")]
    IF    not ${tem_numero}    RETURN    ${1}
    ${quantidade}=    Get Text    ${slot}//span[contains(@class,"inventory-quantity")]
    RETURN    ${{int(re.sub(r"\D", "", $quantidade))}}
