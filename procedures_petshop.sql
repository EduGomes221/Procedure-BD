SELECT current_database();


CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100)
);

CREATE TABLE pets (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    cliente_id INT
);

CREATE TABLE servicos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100)
);

CREATE TABLE agendamentos (
    id SERIAL PRIMARY KEY,
    pet_id INT,
    servico_id INT,
    data_agendamento DATE
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public';


CREATE OR REPLACE PROCEDURE aplicar_desconto(
    p_produto_id INT,
    p_percentual NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_preco NUMERIC;
BEGIN

    IF p_percentual < 1 OR p_percentual > 100 THEN
        RAISE EXCEPTION 'Percentual inválido';
    END IF;

    SELECT preco INTO v_preco
    FROM produtos
    WHERE id = p_produto_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produto não existe';
    END IF;

    v_preco := v_preco - (v_preco * p_percentual / 100);

    IF v_preco < 1 THEN
        RAISE EXCEPTION 'Preço menor que R$1';
    END IF;

    UPDATE produtos
    SET preco = v_preco
    WHERE id = p_produto_id;

END;
$$;


CREATE OR REPLACE PROCEDURE cadastrar_agendamento(
    p_pet_id INT,
    p_servico_id INT,
    p_data DATE
)
LANGUAGE plpgsql
AS $$
BEGIN

    IF NOT EXISTS (SELECT 1 FROM pets WHERE id = p_pet_id) THEN
        RAISE EXCEPTION 'Pet não existe';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM servicos WHERE id = p_servico_id) THEN
        RAISE EXCEPTION 'Serviço não existe';
    END IF;

    IF p_data < CURRENT_DATE THEN
        RAISE EXCEPTION 'Data inválida';
    END IF;

    INSERT INTO agendamentos (pet_id, servico_id, data_agendamento)
    VALUES (p_pet_id, p_servico_id, p_data);

END;
$$;


CREATE OR REPLACE PROCEDURE transferir_pet(
    p_pet_id INT,
    p_novo_cliente_id INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_atual INT;
BEGIN

    SELECT cliente_id INTO v_atual
    FROM pets
    WHERE id = p_pet_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pet não existe';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id = p_novo_cliente_id) THEN
        RAISE EXCEPTION 'Cliente não existe';
    END IF;

    IF v_atual = p_novo_cliente_id THEN
        RAISE EXCEPTION 'Pet já pertence ao cliente';
    END IF;

    UPDATE pets
    SET cliente_id = p_novo_cliente_id
    WHERE id = p_pet_id;

END;
$$;

CALL aplicar_desconto(1, 10);
CALL cadastrar_agendamento(1, 1, CURRENT_DATE + 1);
CALL transferir_pet(1, 1);

INSERT INTO clientes (nome) VALUES ('João');

INSERT INTO pets (nome, cliente_id)
VALUES ('Rex', 1);

INSERT INTO clientes (nome) VALUES ('Maria');

CALL transferir_pet(1, 2);

