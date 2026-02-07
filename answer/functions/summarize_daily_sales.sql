 -- 指定された期間（開始日と終了日）の注文および注文明細のテストデータを生成するPL/pgSQL関数を作成してください。

-- 返り値の型変えた場合用とか
DROP FUNCTION IF EXISTS summarize_daily_sales(DATE);

CREATE OR REPLACE FUNCTION summarize_daily_sales(target_date DATE)
RETURNS void 
LANGUAGE plpgsql
AS $$
DECLARE

BEGIN

-- RAISE NOTICE '--- テスト ---';

INSERT INTO daily_sales_summary(summary_date, product_id, total_quantity_sold, total_sales_amount)
SELECT target_date, products.product_id, SUM(quantity), SUM(quantity * price)
FROM orders
JOIN order_details ON order_details.order_id = orders.order_id
JOIN products ON order_details.product_id = products.product_id
WHERE orders.order_datetime::DATE = target_date
GROUP BY products.product_id;

-- pgSQLに何も影響がなかったらfalseを返す
IF NOT FOUND THEN
    RAISE NOTICE '%の売り上げデータはありません', target_date;
END IF;

END;
$$ ;


----------------------
-- TODO: テストデータ作成された時以外の日数を受け取った場合の制御がない。でも今度でいいか。。
-- NOTE: TIMESTAMPには時刻も含まれているからDATEに型変換
-- NOTE: SUMを書いたら、何をもとにまとめたいかを定義するGROUP BYを必ず書いておく。
-- Javaとは異なり、こっちが指定したらそれについてループを書かなくても全部とってくる。
-- GROUP_BYで指定したものがレコードに存在すれば、SUMで全てそのidに基づく対象エリアを合計してくれるから、loop書かなくていい。
-- そして、joinしてテーブルたちが一列になっているから、products.priceと書かなくても、priceだけでsqlが見つけてくれる。
