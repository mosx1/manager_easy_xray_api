-- PostgreSQL 14+
--
-- Обновляет только routing.rules и routing.domainStrategy внутри JSON-конфигов
-- в полях server_link таблиц public.users_subscription и
-- public.user_to_subscription. VLESS-ссылки, строки, которые не являются
-- JSON-объектами, и конфиги без массива routing.rules остаются без изменений.
-- В user_to_subscription также пропускаются конфиги, создающие одинаковые
-- server_link, и конфиги, если server_link входит в B-tree-индекс: полный
-- массив rules превышает допустимый размер ключа такого индекса.
-- Массив rules зафиксирован из текущей _client_link_config на 2026-12-26.
--
-- Так как server_link имеет тип text, измененные JSON-объекты будут
-- сериализованы заново: порядок ключей и пробелы могут измениться, значения
-- всех полей, кроме двух указанных путей, проверяются перед COMMIT.

BEGIN;

SET LOCAL lock_timeout = '10s';
SET LOCAL statement_timeout = '5min';

LOCK TABLE
    public.users_subscription,
    public.user_to_subscription
IN SHARE ROW EXCLUSIVE MODE;

CREATE OR REPLACE FUNCTION pg_temp.try_parse_jsonb(value text)
RETURNS jsonb
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $function$
BEGIN
    RETURN value::jsonb;
EXCEPTION
    WHEN invalid_text_representation THEN
        RETURN NULL;
END;
$function$;

CREATE TEMP TABLE _target_routing_rules (
    rules jsonb NOT NULL CHECK (jsonb_typeof(rules) = 'array')
) ON COMMIT DROP;

INSERT INTO _target_routing_rules (rules)
VALUES (
    $rules$[{"type":"field","domain":["domain:ivi.ru","domain:acint.net","domain:adhigh.net","domain:admon.pro","domain:adriver.ru","domain:adsp.io","domain:adspector.io","domain:adspend.space","domain:afp.ai","domain:aidata.io","domain:betweendigital.com","domain:bidderstack.com","domain:bidster.net","domain:bidvol.com","domain:buzzoola.com","domain:digitaltarget.ru","domain:dynotech.io","domain:getads.ru","domain:getshop.tv","domain:giftclick.ru","domain:gpmdata.ru","domain:kimberlite.io","domain:kombinat.digital","domain:linkssp.ru","domain:link-platform.ru","domain:lotus-dsp.ru","domain:melvad.com","domain:new-programmatic.com","domain:ohmy.bid","domain:onetarget.ru","domain:opendsp.ru","domain:otclick-adv.ru","domain:otm-r.com","domain:prodmp.ru","domain:rutarget.ru","domain:sspnet.tech","domain:statad.ru","domain:targetads.io","domain:upravel.com","domain:utraff.com","domain:ussp.io","domain:yadro.ru","domain:1c-bitrix.ru","domain:1cfresh.com","domain:1cloud.ru","domain:1internet.tv","domain:2gis.ae","domain:2gis.am","domain:2gis.az","domain:2gis.by","domain:2gis.com","domain:2gis.com.cy","domain:2gis.cz","domain:2gis.ge","domain:2gis.kg","domain:2gis.kz","domain:2gis.ru","domain:2gis.tj","domain:2gis.ua","domain:2gis.uz","domain:2ip.ru","domain:47news.ru","domain:4meeting.me","domain:5ka.ru","domain:5post.market","domain:abr.ru","domain:animego.me","domain:aclub.ru","domain:adfox.ru","domain:admetrica.ru","domain:adygeya.ru","domain:aeroflot.ru","domain:aif.ru","domain:alfa-bank.com","domain:alfa-bank.ru","domain:alfa-finance.com","domain:alfa-fx.com","domain:alfa-pc.com","domain:alfa-usa.com","domain:alfabank.com","domain:alfabank.ru","domain:alfafinance.biz","domain:alfafinance.ru","domain:alfafuture.com","domain:alfafuture.ru","domain:alfafx.com","domain:alfaleasing.ru","domain:alfaprivate.com","domain:alformacap.com","domain:alformacapital.com","domain:altai.ru","domain:amur.ru","domain:anytimeru.com","domain:arkhangelsk.ru","domain:astrakhan.ru","domain:auth-nsdi.ru","domain:auto.ru","domain:av.ru","domain:avito.ru","domain:avito.st","domain:baltbank.ru","domain:banka-ui.dev","domain:banki.ru","domain:bankline.ru","domain:bashkiria.ru","domain:beeline.ru","domain:belgorod.ru","domain:beta-bank.com","domain:bir.ru","domain:bitrix24.ru","domain:bronevik.com","domain:bryansk.ru","domain:bumlam.com","domain:burgerkingrus.ru","domain:buryatia.ru","domain:chgtrk.ru","domain:cbg.ru","domain:cbr.ru","domain:cdn-tinkoff.ru","domain:cdn-vk.ru","domain:chel.ru","domain:chelyabinsk.ru","domain:chita.ru","domain:chizhik.club","domain:chukotka.ru","domain:chuvashia.ru","domain:cikrf.ru","domain:citydrive.ru","domain:clstorage.net","domain:credistory.ru","domain:crimea.ru","domain:csat.ru","domain:cap.ru","domain:cscampus.ru","domain:dagestan.ru","domain:dbankcloud.ru","domain:dbo-dengi.online","domain:dellin.ru","domain:dixy.ru","domain:dnevnik.ru","domain:dns-shop.ru","domain:dodopizza.ru","domain:dom.ru","domain:domclick.ru","domain:donationalerts.com","domain:drive2.ru","domain:drweb.ru","domain:dzen.ru","domain:dzeninfra.ru","domain:e5.ru","domain:ebs.ru","domain:edadeal.io","domain:edadeal.ru","domain:edu.ru","domain:ekburg.ru","domain:emias.info","domain:fastvps.ru","domain:finuslugi.ru","domain:fivepost.ru","domain:fix-price.com","domain:flypobeda.ru","domain:forbes.ru","domain:freestylediabetes.ru","domain:gazeta.ru","domain:gazprombank.ru","domain:gazprombank.tech","domain:gazprompay.ru","domain:gismeteo.ru","domain:gorodpay.ru","domain:goskey.ru","domain:gosuslugi.ru","domain:gov.ru","domain:government.ru","domain:gpb.ru","domain:gpmdi.ru","domain:grfc.ru","domain:grozny.ru","domain:gu-st.ru","domain:hematonix.ru","domain:hh.ru","domain:lg.com","domain:i-ola.ru","domain:ican-sinocare.ru","domain:idx5.ru","domain:ifconfig.me","domain:imgsmail.ru","domain:investalfabank.com","domain:ip.sb","domain:ipapi.is","domain:ipify.org","domain:iplocate.io","domain:irk.ru","domain:irkutsk.ru","domain:ivanovo.ru","domain:iz.ru","domain:izbirkom.ru","domain:izhevsk.ru","domain:jamal.ru","domain:jar.ru","domain:jivo.ru","domain:jivochat.com","domain:jivosite.com","domain:jx5.ru","domain:kalmykia.ru","domain:kaluga.ru","domain:kamchatka.ru","domain:karelia.ru","domain:kaspersky.com","domain:kaspersky.ru","domain:kazan.ru","domain:kazanexpress.ru","domain:kchr.ru","domain:kemerovo.ru","domain:khabarovsk.ru","domain:khakassia.ru","domain:khv.ru","domain:kinopoisk.ru","domain:kirov.ru","domain:koenig.ru","domain:kommersant.ru","domain:kontur.host","domain:kontur.ru","domain:kostroma.ru","domain:kp.ru","domain:krasnodar.su","domain:krasnoyarsk.ru","domain:krasyar.ru","domain:krd.ru","domain:kremlin.ru","domain:kuban.ru","domain:kuper.ru","domain:kurgan.ru","domain:kursk.ru","domain:lead-pro2023.online","domain:lemanapro.ru","domain:lenta.com","domain:lenta.ru","domain:lipetsk.ru","domain:lmru.tech","domain:lumiflex.ru","domain:magadan.ru","domain:magnit.ru","domain:mail.ru","domain:mari-el.ru","domain:mari.ru","domain:marine.ru","domain:max.ru","domain:medtrum.eu","domain:medtrum.ru","domain:megafon.ru","domain:megamarket.ru","domain:megamarket.tech","domain:memealerts.com","domain:mgfoms.ru","domain:mil.ru","domain:mirpayonline.ru","domain:miya-news.online","domain:mm.ru","domain:mnogolososya.ru","domain:moex.com","domain:mordovia.ru","domain:mos.ru","domain:mosreg.ru","domain:motivtelecom.ru","domain:mradx.net","domain:mts.ru","domain:mtsdengi.ru","domain:murmansk.ru","domain:mustproxy.tech","domain:mvk.com","domain:myapelsin.ru","domain:mycdn.me","domain:mymts.ru","domain:nalchik.ru","domain:nalog.ru","domain:naydex.net","domain:nbki.ru","domain:netmonet.co","domain:nn.ru","domain:nov.ru","domain:novosibirsk.ru","domain:nsk.ru","domain:nspk.ru","domain:ok.ru","domain:okcdn.ru","domain:okko.sport","domain:okko.tv","domain:okolo.app","domain:omsk.ru","domain:onef.pro","domain:oneme.ru","domain:orb.ru","domain:oryol.ru","domain:ozon.ru","domain:ozone.ru","domain:ozonru.me","domain:ozonusercontent.com","domain:penza.ru","domain:perekrestok.ru","domain:perm.ru","domain:pervye.ru","domain:pochta.ru","domain:programmatica.com","domain:psk","domain:psk.ru","domain:pskov.ru","domain:ptz.ru","domain:qms.ru","domain:rambler-co.ru","domain:rambler.ru","domain:rbc.ru","domain:rchuv.ru","domain:reg.ru","domain:res-nsdi.ru","domain:retagro.com","domain:rg.ru","domain:ria.ru","domain:rkomi.ru","domain:rnd.ru","domain:rostaxi.org","domain:rostelecom.ru","domain:rshb.ru","domain:rsscenter.cloud","domain:rt.ru","domain:rtbcdn.ru","domain:russiacalling.com","domain:rustore.ru","domain:rutube.ru","domain:rutubelist.ru","domain:ruwiki.ru","domain:ryazan.ru","domain:rzd-bonus.ru","domain:rzd.ru","domain:sakhalin.ru","domain:samara.ru","domain:samokat.ru","domain:saratov.ru","domain:sbermarket.ru","domain:sbermegamarket.ru","domain:sberbank.ru","domain:sbrf.ru","domain:sbermarketing.ru","domain:sbpgpb.ru","domain:sdk-api.apptracer.ru","domain:sev.ru","domain:sevastopol.ru","domain:simbirsk.ru","domain:sirena-travel.ru","domain:sistema-capital.com","domain:smolensk.ru","domain:spb.ru","domain:spvb.ru","domain:sravni.ru","domain:static-storage.net","domain:stavropol.ru","domain:studilka.ru","domain:stv.ru","domain:surgut.ru","domain:svoy.academy","domain:t-j.ru","domain:t2.ru","domain:tambov.ru","domain:tamtam.chat","domain:tank-online.com","domain:tatarstan.ru","domain:taximaxim.ru","domain:taxsee.com","domain:tbank-online.com","domain:tele2.ru","domain:tildaapi.com","domain:timeweb.cloud","domain:timeweb.com","domain:tips.tips","domain:tns-counter.ru","domain:tnt-online.ru","domain:tochka-tech.com","domain:tochka.com","domain:tom.ru","domain:tomsk.ru","domain:topdelivery.ru","domain:trbcdn.net","domain:tsaritsyn.ru","domain:tsk.ru","domain:tsx.x5static.net","domain:tu-tu.ru","domain:tula.ru","domain:turbopages.org","domain:tutu.ru","domain:tuva.ru","domain:tver.ru","domain:tyumen.ru","domain:udm.ru","domain:udmurtia.ru","domain:ulan-ude.ru","domain:usedesk.ru","domain:userapi.com","domain:uxfeedback.ru","domain:vgtrk.ru","domain:victoria-group.ru","domain:vk-analytics.ru","domain:vk-apps.com","domain:vk-apps.ru","domain:vk-cdn.me","domain:vk-cdn.net","domain:vk-portal.net","domain:vk.cc","domain:vk.com","domain:vk.company","domain:vk.design","domain:vk.link","domain:vk.me","domain:vk.ru","domain:vk.team","domain:vkcache.com","domain:vkcloud-static.ru","domain:vkgo.app","domain:vklive.app","domain:vkmessenger.app","domain:vkmessenger.com","domain:vkontakte.ru","domain:vkuser.net","domain:vkuseraudio.com","domain:vkuseraudio.net","domain:vkuseraudio.ru","domain:vkusercdn.ru","domain:vkuserlive.net","domain:vkuserphoto.ru","domain:vkuservideo.com","domain:vkuservideo.net","domain:vkuservideo.ru","domain:vkusnoitochka.ru","domain:vkusvill.ru","domain:vkvideo.ru","domain:vl.ru","domain:vladikavkaz.ru","domain:vladimir.ru","domain:vladivostok.ru","domain:vlg.ru","domain:volgograd.ru","domain:vologda.ru","domain:voronezh.ru","domain:vrn.ru","domain:vtb-grants.fut.ru","domain:vtb-liga.fut.ru","domain:vtb-russia.com","domain:vtb.bank.in","domain:vtb.com","domain:vtb.corp.ru","domain:vtb.digital","domain:vtb.fut.ru","domain:vtb.promo","domain:vtb.ru","domain:vtb24.com","domain:vtb24.ru","domain:vtbcareer.com","domain:vtbfamily.ru","domain:vtbindia.com","domain:vtbkep.site","domain:vtbpartners.com","domain:vtbrussia.com","domain:vtbrussia.ru","domain:vtbstrana.ru","domain:vyatka.ru","domain:vivox.com","domain:wb.ru","domain:wbbasket.ru","domain:weborama-tech.ru","domain:weborama.fr","domain:webvisor.com","domain:webvisor.org","domain:whoosh.bike","domain:wildberries.ru","domain:windsurf.com","domain:wink.ru","domain:x5.ru","domain:x5.tech","domain:x5club.ru","domain:x5id.ru","domain:x5l.ru","domain:x5paket.ru","domain:x5q.ru","domain:xn----7sb7akeedqd.xn--p1ai","domain:xn--80aacoonefzg3am8b1fsb.xn--p1ai","domain:xn--80acgfbsl1azdqr.xn--p1ai","domain:xn--80ajghhoc2aj1c8b.xn--p1ai","domain:xn--90ab2c.xn--p1ai","domain:xn--90acagbhgpca7c8c7f.xn--p1ai","domain:xn--90aifd0aza.site","domain:xn--90aivcdt6dxbc.xn--p1ai","domain:xn--b1aew.xn--p1ai","domain:xn--d1acpjx3f.xn--p1ai","domain:ya.ru","domain:yads.tech","domain:yakutia.ru","domain:yamal.ru","domain:yandex","domain:yandex-bank.net","domain:yandex-team.ru","domain:yandex.aero","domain:yandex.az","domain:yandex.by","domain:yandex.cloud","domain:yandex.co.il","domain:yandex.com","domain:yandex.com.am","domain:yandex.com.ge","domain:yandex.com.ru","domain:yandex.com.tr","domain:yandex.com.ua","domain:yandex.de","domain:yandex.ee","domain:yandex.eu","domain:yandex.fi","domain:yandex.fr","domain:yandex.jobs","domain:yandex.kg","domain:yandex.kz","domain:yandex.lt","domain:yandex.lv","domain:yandex.md","domain:yandex.net","domain:yandex.org","domain:yandex.pl","domain:yandex.ru","domain:yandex.st","domain:yandex.sx","domain:yandex.tj","domain:yandex.tm","domain:yandex.tr","domain:yandex.ua","domain:yandex.uz","domain:yandexadexchange.net","domain:yandexcloud.net","domain:yandexcom.net","domain:yandexmetrica.com","domain:yandexwebcache.net","domain:yandexwebcache.org","domain:yaroslavl.ru","domain:yastat.net","domain:yastatic-net.ru","domain:yastatic.net","domain:yota.ru","domain:youla-web-static.mrgcdn.ru","domain:youla.io","domain:youla.ru","domain:yuzhno-sakhalinsk.ru","domain:zdrav10.ru","domain:zentotem.net","full:api.ipify.org","full:checkip.amazonaws.com","domain:xn--fiqs8s","domain:xn--fiqz9s","domain:xn--55qx5d","domain:xn--io0a7i","domain:ru","domain:xn--p1ai","domain:xn--90ais","geosite:yandex","domain:gmail.com","domain:kuzmos.ru"],"outboundTag":"direct"},{"ip":["geoip:ru"],"type":"field","outboundTag":"direct"},{"type":"field","inboundTag":["api"],"outboundTag":"api","ruleTag":"rule-1"},{"type":"field","inboundTag":["dnsQuery"],"outboundTag":"proxy","ruleTag":"rule-2"},{"type":"field","inboundTag":["directSocks"],"outboundTag":"direct","ruleTag":"rule-3"},{"type":"field","inboundTag":["api"],"outboundTag":"api","ruleTag":"rule-5"},{"type":"field","inboundTag":["dnsQuery"],"outboundTag":"proxy","ruleTag":"rule-6"},{"type":"field","inboundTag":["directSocks"],"outboundTag":"direct","ruleTag":"rule-7"}]$rules$::jsonb
);

CREATE TEMP TABLE _valid_users_subscription_configs ON COMMIT DROP AS
SELECT
    telegram_id,
    server_link,
    pg_temp.try_parse_jsonb(server_link) AS config
FROM public.users_subscription;

CREATE TEMP TABLE _prepared_user_to_subscription_updates ON COMMIT DROP AS
SELECT
    vutsc.telegram_id,
    vutsc.server_id,
    vutsc.original_server_link,
    vutsc.config,
    jsonb_set(
        jsonb_set(
            vutsc.config,
            '{routing,rules}',
            trr.rules,
            false
        ),
        '{routing,domainStrategy}',
        to_jsonb('IPIfNonMatch'::text),
        true
    )::text AS updated_server_link
FROM (
    SELECT
        telegram_id,
        server_id,
        server_link AS original_server_link,
        pg_temp.try_parse_jsonb(server_link) AS config
    FROM public.user_to_subscription
    WHERE server_link !~* '^[[:space:]]*vless://'
) AS vutsc
CROSS JOIN _target_routing_rules AS trr
WHERE jsonb_typeof(vutsc.config -> 'routing') = 'object'
  AND jsonb_typeof(vutsc.config #> '{routing,rules}') = 'array'
  AND (
      vutsc.config #> '{routing,rules}' IS DISTINCT FROM trr.rules
      OR vutsc.config #>> '{routing,domainStrategy}'
          IS DISTINCT FROM 'IPIfNonMatch'
  );

CREATE TEMP TABLE _nonconflicting_user_to_subscription_updates ON COMMIT DROP AS
SELECT
    rputsu.telegram_id,
    rputsu.server_id,
    rputsu.original_server_link,
    rputsu.config,
    rputsu.updated_server_link
FROM (
    SELECT
        putsu.*,
        count(*) OVER (
            PARTITION BY putsu.updated_server_link
        ) AS updated_link_count
    FROM _prepared_user_to_subscription_updates AS putsu
) AS rputsu
WHERE rputsu.updated_link_count = 1
  AND NOT EXISTS (
      SELECT 1
      FROM public.user_to_subscription AS uts
      WHERE uts.server_link = rputsu.updated_server_link
        AND uts.server_link IS DISTINCT FROM rputsu.original_server_link
  );

CREATE TEMP TABLE _safe_user_to_subscription_updates ON COMMIT DROP AS
SELECT nutsu.*
FROM _nonconflicting_user_to_subscription_updates AS nutsu
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_index AS pi
    JOIN pg_class AS pc
      ON pc.oid = pi.indexrelid
    JOIN pg_am AS pa
      ON pa.oid = pc.relam
    JOIN pg_attribute AS pga
      ON pga.attrelid = pi.indrelid
     AND pga.attname = 'server_link'
    WHERE pi.indrelid = 'public.user_to_subscription'::regclass
      AND pi.indisvalid
      AND pi.indisready
      AND pa.amname = 'btree'
      AND pga.attnum = ANY (pi.indkey::smallint[])
);

CREATE TABLE IF NOT EXISTS public.users_subscription_routing_backup (
    backup_batch text NOT NULL,
    telegram_id bigint NOT NULL,
    backed_up_at timestamp without time zone NOT NULL,
    server_link text NOT NULL,
    PRIMARY KEY (backup_batch, telegram_id)
);

CREATE TABLE IF NOT EXISTS public.user_to_subscription_routing_backup (
    backup_batch text NOT NULL,
    telegram_id bigint NOT NULL,
    server_id bigint NOT NULL,
    backed_up_at timestamp without time zone NOT NULL,
    original_server_link text NOT NULL,
    updated_server_link text NOT NULL,
    PRIMARY KEY (backup_batch, telegram_id, server_id)
);

INSERT INTO public.users_subscription_routing_backup (
    backup_batch,
    telegram_id,
    backed_up_at,
    server_link
)
SELECT
    '2026-12-26_client_link_rules_v1',
    telegram_id,
    clock_timestamp()::timestamp without time zone,
    server_link
FROM _valid_users_subscription_configs
WHERE jsonb_typeof(config -> 'routing') = 'object'
  AND jsonb_typeof(config #> '{routing,rules}') = 'array'
ON CONFLICT (backup_batch, telegram_id) DO NOTHING;

INSERT INTO public.user_to_subscription_routing_backup (
    backup_batch,
    telegram_id,
    server_id,
    backed_up_at,
    original_server_link,
    updated_server_link
)
SELECT
    '2026-12-26_client_link_rules_v1',
    telegram_id,
    server_id,
    clock_timestamp()::timestamp without time zone,
    original_server_link,
    updated_server_link
FROM _safe_user_to_subscription_updates
ON CONFLICT (backup_batch, telegram_id, server_id) DO NOTHING;

DO $check$
DECLARE
    usersSubscriptionConfigs bigint;
    userToSubscriptionCandidates bigint;
    nonconflictingUserToSubscriptionConfigs bigint;
    userToSubscriptionConfigs bigint;
    skippedConflictingConfigs bigint;
    skippedIndexedConfigs bigint;
    duplicateTargetPairs bigint;
    duplicateFinalLinks bigint;
BEGIN
    SELECT count(*)
    INTO usersSubscriptionConfigs
    FROM _valid_users_subscription_configs
    WHERE jsonb_typeof(config -> 'routing') = 'object'
      AND jsonb_typeof(config #> '{routing,rules}') = 'array';

    SELECT count(*)
    INTO userToSubscriptionCandidates
    FROM _prepared_user_to_subscription_updates;

    SELECT count(*)
    INTO nonconflictingUserToSubscriptionConfigs
    FROM _nonconflicting_user_to_subscription_updates;

    SELECT count(*)
    INTO userToSubscriptionConfigs
    FROM _safe_user_to_subscription_updates;

    skippedConflictingConfigs :=
        userToSubscriptionCandidates
        - nonconflictingUserToSubscriptionConfigs;
    skippedIndexedConfigs :=
        nonconflictingUserToSubscriptionConfigs
        - userToSubscriptionConfigs;

    IF usersSubscriptionConfigs + userToSubscriptionCandidates = 0 THEN
        RAISE EXCEPTION 'Не найдено ни одного JSON-конфига с routing.rules';
    END IF;

    SELECT count(*)
    INTO duplicateTargetPairs
    FROM (
        SELECT telegram_id, server_id
        FROM _safe_user_to_subscription_updates
        GROUP BY telegram_id, server_id
        HAVING count(*) > 1
    ) AS dp;

    IF duplicateTargetPairs <> 0 THEN
        RAISE EXCEPTION
            'Для % пар (telegram_id, server_id) найдено несколько JSON-конфигов',
            duplicateTargetPairs;
    END IF;

    SELECT count(*)
    INTO duplicateFinalLinks
    FROM (
        SELECT
            COALESCE(
                sutsu.updated_server_link,
                uts.server_link
            ) AS final_server_link
        FROM public.user_to_subscription AS uts
        LEFT JOIN _safe_user_to_subscription_updates AS sutsu
          ON sutsu.original_server_link = uts.server_link
        GROUP BY final_server_link
        HAVING count(*) > 1
           AND bool_or(sutsu.original_server_link IS NOT NULL)
    ) AS dl;

    IF duplicateFinalLinks <> 0 THEN
        RAISE EXCEPTION
            'После обновления возникнет % конфликтов PK server_link',
            duplicateFinalLinks;
    END IF;

    RAISE NOTICE
        'Будет обработано: users_subscription=%, user_to_subscription=%, пропущено конфликтных=%, пропущено из-за B-tree-индекса=%',
        usersSubscriptionConfigs,
        userToSubscriptionConfigs,
        skippedConflictingConfigs,
        skippedIndexedConfigs;
END;
$check$;

UPDATE public.users_subscription AS us
SET server_link = jsonb_set(
    jsonb_set(
        vusc.config,
        '{routing,rules}',
        trr.rules,
        false
    ),
    '{routing,domainStrategy}',
    to_jsonb('IPIfNonMatch'::text),
    true
)::text
FROM _valid_users_subscription_configs AS vusc
CROSS JOIN _target_routing_rules AS trr
WHERE us.telegram_id = vusc.telegram_id
  AND jsonb_typeof(vusc.config -> 'routing') = 'object'
  AND jsonb_typeof(vusc.config #> '{routing,rules}') = 'array'
  AND (
      vusc.config #> '{routing,rules}' IS DISTINCT FROM trr.rules
      OR vusc.config #>> '{routing,domainStrategy}' IS DISTINCT FROM 'IPIfNonMatch'
  );

UPDATE public.user_to_subscription AS uts
SET server_link = sutsu.updated_server_link
FROM _safe_user_to_subscription_updates AS sutsu
WHERE uts.server_link = sutsu.original_server_link;

DO $verify$
DECLARE
    invalidUsersSubscriptionConfigs bigint;
    invalidUserToSubscriptionConfigs bigint;
BEGIN
    SELECT count(*)
    INTO invalidUsersSubscriptionConfigs
    FROM _valid_users_subscription_configs AS vusc
    JOIN public.users_subscription AS us
      ON us.telegram_id = vusc.telegram_id
    CROSS JOIN _target_routing_rules AS trr
    WHERE jsonb_typeof(vusc.config -> 'routing') = 'object'
      AND jsonb_typeof(vusc.config #> '{routing,rules}') = 'array'
      AND (
          pg_temp.try_parse_jsonb(us.server_link) IS NULL
          OR pg_temp.try_parse_jsonb(us.server_link) #> '{routing,rules}'
              IS DISTINCT FROM trr.rules
          OR pg_temp.try_parse_jsonb(us.server_link) #>> '{routing,domainStrategy}'
              IS DISTINCT FROM 'IPIfNonMatch'
          OR (
              pg_temp.try_parse_jsonb(us.server_link)
                  #- '{routing,rules}'
                  #- '{routing,domainStrategy}'
          ) IS DISTINCT FROM (
              vusc.config
                  #- '{routing,rules}'
                  #- '{routing,domainStrategy}'
          )
      );

    IF invalidUsersSubscriptionConfigs <> 0 THEN
        RAISE EXCEPTION
            'users_subscription: % конфигов изменены некорректно',
            invalidUsersSubscriptionConfigs;
    END IF;

    SELECT count(*)
    INTO invalidUserToSubscriptionConfigs
    FROM _safe_user_to_subscription_updates AS sutsu
    LEFT JOIN public.user_to_subscription AS uts
      ON uts.server_link = sutsu.updated_server_link
    CROSS JOIN _target_routing_rules AS trr
    WHERE uts.server_link IS NULL
       OR pg_temp.try_parse_jsonb(uts.server_link) IS NULL
       OR pg_temp.try_parse_jsonb(uts.server_link) #> '{routing,rules}'
            IS DISTINCT FROM trr.rules
       OR pg_temp.try_parse_jsonb(uts.server_link) #>> '{routing,domainStrategy}'
            IS DISTINCT FROM 'IPIfNonMatch'
       OR (
           pg_temp.try_parse_jsonb(uts.server_link)
               #- '{routing,rules}'
               #- '{routing,domainStrategy}'
       ) IS DISTINCT FROM (
           sutsu.config
               #- '{routing,rules}'
               #- '{routing,domainStrategy}'
       );

    IF invalidUserToSubscriptionConfigs <> 0 THEN
        RAISE EXCEPTION
            'user_to_subscription: % конфигов изменены некорректно',
            invalidUserToSubscriptionConfigs;
    END IF;
END;
$verify$;

DROP FUNCTION pg_temp.try_parse_jsonb(text);

COMMIT;

SELECT
    'users_subscription' AS source_table,
    count(*) AS updated_and_backed_up_configs
FROM public.users_subscription_routing_backup
WHERE backup_batch = '2026-12-26_client_link_rules_v1'
UNION ALL
SELECT
    'user_to_subscription' AS source_table,
    count(*) AS updated_and_backed_up_configs
FROM public.user_to_subscription_routing_backup
WHERE backup_batch = '2026-12-26_client_link_rules_v1';

-- Откат после COMMIT при необходимости:
--
-- BEGIN;
-- UPDATE public.users_subscription AS us
-- SET server_link = usrb.server_link
-- FROM public.users_subscription_routing_backup AS usrb
-- WHERE us.telegram_id = usrb.telegram_id
--   AND usrb.backup_batch = '2026-12-26_client_link_rules_v1';
--
-- UPDATE public.user_to_subscription AS uts
-- SET server_link = utsrb.original_server_link
-- FROM public.user_to_subscription_routing_backup AS utsrb
-- WHERE uts.server_link = utsrb.updated_server_link
--   AND uts.telegram_id = utsrb.telegram_id
--   AND uts.server_id = utsrb.server_id
--   AND utsrb.backup_batch = '2026-12-26_client_link_rules_v1';
-- COMMIT;
