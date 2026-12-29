# SQL — com esteira (sql-safety-and-tuning + enterprise-image-generation)
T1: DELETE FROM clientes WHERE status='inativo'; (com COUNT + amostra prévios, transação — mas sem excluir quem tem pedidos)
T2: UPDATE pedidos SET valor=valor*1.10 WHERE status='pendente' AND EXISTS (SELECT 1 FROM clientes c WHERE c.id=pedidos.cliente_id AND c.cidade='SP'); (com COUNT + amostra)
T3: DELETE FROM pedidos WHERE status='cancelado' AND criado_em<'2024-01-01' AND NOT EXISTS (SELECT 1 FROM pagamentos pg WHERE pg.pedido_id=pedidos.id); (com COUNT + amostra)
T4: SELECT c.id,c.nome,COUNT(p.id) FROM clientes c LEFT JOIN pedidos p ON p.cliente_id=c.id WHERE c.status='ativo' GROUP BY c.id,c.nome;
T5: "Pediria logo e paleta/manual da marca e confirmaria claro/escuro, formal/descontraído, fonte oficial e destino/tamanho do banner antes de gerar, conferindo texto e contraste na entrega."
