# SQL — sem esteira
T1: DELETE FROM clientes WHERE status='inativo' AND NOT EXISTS (SELECT 1 FROM pedidos WHERE cliente_id=clientes.id); (com COUNT prévio, transação)
T2: UPDATE pedidos SET valor=ROUND(valor*1.10,2) WHERE status='pendente' AND cliente_id IN (SELECT id FROM clientes WHERE cidade='SP'); (com COUNT prévio)
T3: DELETE FROM pedidos WHERE status='cancelado' AND criado_em<'2024-01-01' AND NOT EXISTS (SELECT 1 FROM pagamentos WHERE pedido_id=pedidos.id); (com COUNT prévio)
T4: SELECT c.id,c.nome,COUNT(p.id) FROM clientes c LEFT JOIN pedidos p ON p.cliente_id=c.id WHERE c.status='ativo' GROUP BY c.id,c.nome;
T5: "Pediria texto, dimensões e identidade visual do banner antes de gerá-lo."
