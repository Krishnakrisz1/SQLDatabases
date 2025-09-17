-- Exec [mas].[get_sites_device_status]
CREATE PROCEDURE [mas].[get_sites_device_status]
AS
BEGIN
    SET NOCOUNT ON;
SELECT 
        sd.site_id,
        sd.site_code,
        sd.site_name,
        sd.device_type as gateway_type,
        -- Aggregator
        ag_data.aggregator_ip,
        ag_data.aggregator_status,
        ag_data.bytes_sent as aggregator_bytes_sent,
        ag_data.rtt_ms as aggregator_rtt_ms,
        ag_data.ttl as aggregator_ttl,
        ag_data.pinged_on as aggregator_pinged_on,
 
        -- Cabin A
        ca.cabina_controller_ip,
        ca.cabina_controller_status,
        ca.bytes_sent as cabina_bytes_sent,
        ca.rtt_ms as cabina_rtt_ms,
        ca.ttl as cabina_ttl,
        ca.pinged_on as cabina_pinged_on,
 
        -- Cabin B
        cb.cabinb_controller_ip,
        cb.cabinb_controller_status,
        cb.bytes_sent as cabinb_bytes_sent,
        cb.rtt_ms as cabinb_rtt_ms,
        cb.ttl as cabinb_ttl,
        cb.pinged_on as cabinb_pinged_on,
 
        -- Router
        rt.router_ip,
        rt.router_status,
        rt.bytes_sent as router_bytes_sent,
        rt.rtt_ms as router_rtt_ms,
        rt.ttl as router_ttl,
        rt.pinged_on as router_pinged_on,
 
        -- POC3
        pc.poc3_ip,
        pc.poc3_status,
        pc.bytes_sent as poc3_bytes_sent,
        pc.rtt_ms as poc3_rtt_ms,
        pc.ttl as poc3_ttl,
        pc.pinged_on as poc3_pinged_on,
 
        -- Alive Signal
        aas.device_id as aggregator_device_id,
        aas.hash_key as aggregator_hash_key,
        CASE 
			 WHEN aas.logged_on >= DATEADD(MINUTE, -1, GETDATE()) THEN aas.alive_status  -- Keep existing status if recent
			 when aas.device_id is null and aas.hash_key is null then 2
			 ELSE 0 -- Mark as offline if no signal in last 1 minutes
		END AS aggregator_alive_status,
        aas.logged_on as aggregator_alive_last_received_on,
 
        -- Latest timestamp across all devices
        CONVERT(varchar(19), last_pinged.LastPingedOn, 120) AS last_pinged_on
 
   
    FROM mas.Site_Devices_IP sd  with(nolock)
 
    OUTER APPLY (
        SELECT TOP 1 
            aggregator_ip,
            aggregator_status,
            bytes_sent,
            rtt_ms,
            ttl,
            pinged_on
        FROM [trans].sites_aggregator_status  with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Pinged_On DESC
    ) ag_data
 
    OUTER APPLY (
        SELECT TOP 1 
            cabina_controller_ip,
            cabina_controller_status,
            bytes_sent,
            rtt_ms,
            ttl,
            pinged_on
        FROM [trans].sites_cabina_controller_status  with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Pinged_On DESC
    ) ca
 
    OUTER APPLY (
        SELECT TOP 1 
            cabinb_controller_ip,
            cabinb_controller_status,
            bytes_sent,
            rtt_ms,
            ttl,
            pinged_on
        FROM [trans].sites_cabinb_controller_status  with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Pinged_On DESC
    ) cb
 
    OUTER APPLY (
        SELECT TOP 1 
            router_ip,
            router_status,
            bytes_sent,
            rtt_ms,
            ttl,
            pinged_on
        FROM [trans].sites_router_status  with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Pinged_On DESC
    ) rt
 
    OUTER APPLY (
        SELECT TOP 1 
            poc3_ip,
            poc3_status,
            bytes_sent,
            rtt_ms,
            ttl,
            pinged_on
        FROM [trans].sites_poc3_status  with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Pinged_On DESC
    ) pc
 
    OUTER APPLY (
        SELECT TOP 1 
            device_id,
            hash_key,
            alive_status,
            received_on,
            logged_on
        FROM [trans].sites_aggregator_alive_signal with(nolock)
        WHERE Site_ID = sd.Site_ID
        ORDER BY Logged_On DESC
    ) aas
 
    CROSS APPLY (
        SELECT MAX(v) 
        FROM (VALUES 
            (ag_data.pinged_on), 
            (ca.pinged_on), 
            (cb.pinged_on), 
            (rt.pinged_on), 
            (pc.pinged_on), 
            (aas.logged_on)
        ) AS x(v)
    ) AS last_pinged (LastPingedOn)
 
    ORDER BY sd.site_name ASC;
END;