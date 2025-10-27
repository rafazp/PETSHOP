-- Remove tabelas antigas, se existirem, para um teste limpo
-- (CUIDADO: Isso apaga todos os dados!)
DROP TABLE IF EXISTS CONTEM;
DROP TABLE IF EXISTS COMPRA;
DROP TABLE IF EXISTS PRODUTO;
DROP TABLE IF EXISTS CLIENTE;

-- =============================================================================
-- 1. CREATE TABLES (Definição da Estrutura)
-- =============================================================================

CREATE TABLE CLIENTE (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(20)
);

CREATE TABLE PRODUTO (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    preco DECIMAL(10, 2) NOT NULL CHECK (preco > 0),
    quantidade INT NOT NULL DEFAULT 0 CHECK (quantidade >= 0),
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE COMPRA (
    id INT PRIMARY KEY AUTO_INCREMENT,
    cliente_id INT, -- Chave estrangeira, pode ser NULA
    data_venda DATE NOT NULL,
    valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0
);

CREATE TABLE CONTEM (
    id INT PRIMARY KEY AUTO_INCREMENT,
    compra_id INT NOT NULL, -- Chave estrangeira para a COMPRA
    produto_id INT NOT NULL, -- Chave estrangeira para o PRODUTO
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL
);

-- =============================================================================
-- 2. ALTER TABLES (Definição dos Relacionamentos / Foreign Keys)
-- =============================================================================

-- Uma COMPRA é feita por um CLIENTE.
-- Se o CLIENTE for deletado, a compra fica registrada (SET NULL).
ALTER TABLE COMPRA
    ADD CONSTRAINT fk_compra_cliente
    FOREIGN KEY (cliente_id) REFERENCES CLIENTE(id)
    ON DELETE SET NULL;

-- Um item (CONTEM) pertence a uma COMPRA.
-- Se a COMPRA for deletada, os itens dela são deletados (CASCADE).
ALTER TABLE CONTEM
    ADD CONSTRAINT fk_contem_compra
    FOREIGN KEY (compra_id) REFERENCES COMPRA(id)
    ON DELETE CASCADE;

-- Um item (CONTEM) é de um PRODUTO.
-- Se o PRODUTO for deletado, a operação falha (RESTRICT/PROTECT).
ALTER TABLE CONTEM
    ADD CONSTRAINT fk_contem_produto
    FOREIGN KEY (produto_id) REFERENCES PRODUTO(id)
    ON DELETE RESTRICT; -- (RESTRICT é o equivalente SQL de 'PROTECT')

-- =============================================================================
-- 3. INSERT INTO (População com Dados de Exemplo)
-- =============================================================================

-- Inserir Clientes
INSERT INTO CLIENTE (nome, email, telefone) VALUES
('Rafael Almeida', 'rafael.almeida@email.com', '11988887777'),
('Juliana Costa', 'juliana.costa@email.com', '21999995555'),
('Bruno Martins', 'bruno@email.com', '31977776666');

-- Inserir Produtos
INSERT INTO PRODUTO (nome, categoria, preco, quantidade, ativo) VALUES
('Ração Premium 10kg', 'Alimentação', 180.50, 25, TRUE),
('Casinha de Plástico N° 3', 'Acessórios', 120.00, 10, TRUE),
('Shampoo Antipulgas 500ml', 'Higiene e Beleza', 55.00, 3, TRUE), -- (Estoque baixo)
('Arranhador Torre Média', 'Acessórios', 89.90, 0, TRUE), -- (Estoque zerado)
('Vacina V10 (Dose)', 'Saúde', 90.00, 50, TRUE),
('Petisco Dental Care', 'Alimentação', 25.00, 4, TRUE), -- (Estoque baixo)
('Guia Peitoral P', 'Acessórios', 35.00, 15, FALSE); -- (Produto Inativo)

-- Inserir Compras (Vendas)
-- (Vamos simular uma venda de hoje para o Dashboard)
INSERT INTO COMPRA (cliente_id, data_venda, valor_total) VALUES
(1, CURDATE(), 180.50), -- (Compra ID 1) Rafael comprou hoje
(2, '2025-10-25', 144.90); -- (Compra ID 2) Juliana comprou 2 dias atrás

-- Inserir Itens das Compras (CONTEM)
-- Itens da Compra 1 (ID 1)
INSERT INTO CONTEM (compra_id, produto_id, quantidade, preco_unitario) VALUES
(1, 1, 1, 180.50); -- (1x Ração Premium)

-- Itens da Compra 2 (ID 2)
INSERT INTO CONTEM (compra_id, produto_id, quantidade, preco_unitario) VALUES
(2, 2, 1, 89.90), -- (1x Arranhador) -> ATENÇÃO: Esta compra impede o Produto 2 de ser deletado!
(2, 3, 1, 55.00); -- (1x Shampoo Antipulgas)