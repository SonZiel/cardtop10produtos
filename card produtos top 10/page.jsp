<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<!DOCTYPE html>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="pt-br">
<head>
<meta charset="UTF-8">
<title>Top 10 Produtos</title>
<style>

body{
    font-family: Arial;
    background:#f5f6fa;
}

h2{
    text-align:center;
    margin-top:30px;
}

.container{
    display:grid;
    grid-template-columns:repeat(auto-fit, minmax(220px, 1fr));
    gap:16px;
    padding:24px;
}

.card{
    background:#ffffff;
    border-radius:12px;
    padding:16px;
    box-shadow:0 5px 12px rgba(0,0,0,0.1);
    text-align:center;
    display: none;
    opacity: 0;
    transform: translateY(15px);
    transition: opacity 0.5s ease, transform 0.5s ease;
}

.card.visible{
    display: block;
    opacity: 1;
    transform: translateY(0);
}

.card:hover{
    transform:translateY(-5px);
}

.card.gold {
    border: 3px solid #FFD700;
    box-shadow: 0 5px 20px rgba(255, 215, 0, 0.3);
    background: linear-gradient(135deg, #ffffff 0%, #FFF8DC 100%);
}

.card.silver {
    border: 3px solid #C0C0C0;
    box-shadow: 0 5px 20px rgba(192, 192, 192, 0.3);
    background: linear-gradient(135deg, #ffffff 0%, #F5F5F5 100%);
}

.card.bronze {
    border: 3px solid #CD7F32;
    box-shadow: 0 5px 20px rgba(205, 127, 50, 0.3);
    background: linear-gradient(135deg, #ffffff 0%, #F4E4BC 100%);
}

.rank {
    font-size: 24px;
    font-weight: bold;
    margin-bottom: 10px;
}

.gold .rank { color: #FFD700; }
.silver .rank { color: #C0C0C0; }
.bronze .rank { color: #CD7F32; }

.codigo{
    color:#7f8c8d;
    font-size:14px;
}

.cliente{
    font-size:18px;
    font-weight:bold;
    margin:10px 0;
}

.qtd{
    color:#555;
    margin-top:10px;
}

.valor{
    color:#00a859;
    font-size:20px;
    font-weight:bold;
    margin-top:5px;
}

</style>
<snk:load/>
</head>

<body>

<!--<h3>Top 10 Produtos do Mês</h3>-->
<snk:query var="produtos">
SELECT *
FROM (
    SELECT 
        ITE.CODPROD,
        PRO.DESCRPROD || ' - ' || PRO.MARCA AS DESCRPROD,

        SUM(
            CASE T.TIPMOV
                WHEN 'V' THEN NVL(ITE.QTDNEG,0)
                WHEN 'D' THEN -NVL(ITE.QTDNEG,0)
                ELSE 0
            END
        ) AS QTD_VENDIDA,

        SUM(
            CASE T.TIPMOV
                WHEN 'V' THEN NVL(ITE.VLRTOT,0)
                WHEN 'D' THEN -NVL(ITE.VLRTOT,0)
                ELSE 0
            END
        ) AS VALOR_TOTAL

    FROM TGFCAB CAB

    INNER JOIN TGFITE ITE
        ON CAB.NUNOTA = ITE.NUNOTA

    INNER JOIN TGFPRO PRO
        ON ITE.CODPROD = PRO.CODPROD

    INNER JOIN (
        SELECT CODTIPOPER, MAX(DHALTER) DHALTER
        FROM TGFTOP
        GROUP BY CODTIPOPER
    ) TOPMAX
        ON TOPMAX.CODTIPOPER = CAB.CODTIPOPER

    INNER JOIN TGFTOP T
        ON T.CODTIPOPER = TOPMAX.CODTIPOPER
       AND T.DHALTER = TOPMAX.DHALTER
       AND T.ATUALCOM = 'C'

    WHERE CAB.STATUSNOTA = 'L'
      AND TRUNC(CAB.DTNEG,'MM') = TRUNC(SYSDATE,'MM')

    GROUP BY
        ITE.CODPROD,
        PRO.DESCRPROD,
        PRO.MARCA

    ORDER BY
        VALOR_TOTAL DESC
)
WHERE ROWNUM <= 10

</snk:query>
<div class="container" id="productSlider" style="cursor: pointer;" onclick="openApp('br.com.sankhya.menu.adicional.nuDsb.217.1',{});">
    <c:forEach var="row" items="${produtos.rows}" varStatus="status">
        <c:set var="cardClass">
            <c:choose>
                <c:when test="${status.index == 0}">card gold</c:when>
                <c:when test="${status.index == 1}">card silver</c:when>
                <c:when test="${status.index == 2}">card bronze</c:when>
                <c:otherwise>card</c:otherwise>
            </c:choose>
        </c:set>
        <c:set var="rankText">
            <c:choose>
                <c:when test="${status.index == 0}">1° Campeão</c:when>
                <c:when test="${status.index == 1}">2° Vice</c:when>
                <c:when test="${status.index == 2}">3° Lugar</c:when>
                <c:otherwise></c:otherwise>
            </c:choose>
        </c:set>
        <div class="${cardClass}" data-index="${status.index}">
            <c:if test="${not empty rankText}">
                <div class="rank">${rankText}</div>
            </c:if>
            <div class="codigo">Código:<c:out value="${row.CODPROD}"/></div>
            <div class="Produto"><c:out value="${row.DESCRPROD}"/></div>
            <div class="qtd"><c:out value="${row.QTD_VENDIDA}"/> Vendidos</div>
            <div class="valor">R$ <fmt:formatNumber value="${row.VALOR_TOTAL}" type="number" minFractionDigits="2"/></div>
        </div>
    </c:forEach>
</div>

<script>
(function() {
    const cards = Array.from(document.querySelectorAll('#productSlider .card'));
    if (!cards.length) return;

    const pageSize = 2;
    const totalPages = Math.ceil(cards.length / pageSize);
    let currentPage = 0;

    function showPage(page) {
        const start = page * pageSize;
        const end = start + pageSize;

        cards.forEach((card, idx) => {
            const isVisible = idx >= start && idx < end;
            card.style.display = isVisible ? 'block' : 'none';
            card.classList.toggle('visible', isVisible);
            card.classList.toggle('hidden', !isVisible);
        });
    }

    // Initial render
    showPage(currentPage);

    setInterval(() => {
        currentPage = (currentPage + 1) % totalPages;
        showPage(currentPage);
    }, 6000);
})();
</script>

</body>
</html>