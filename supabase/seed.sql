-- Sample seed data for RDRPS (Areas & Repair Teams)
INSERT INTO public.areas (name, zone_code, traffic_importance) VALUES
    ('Sector F-10', 'F-10', 4),
    ('Sector G-11', 'G-11', 3),
    ('Blue Area (Jinnah Ave)', 'BA-01', 5),
    ('MCS Campus Roads', 'MCS-01', 3),
    ('Saddar Main Bazaar', 'SDR-01', 5)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.repair_teams (team_name, specialization, is_active) VALUES
    ('Alpha Road Crew', 'Asphalt & Pothole Patching', TRUE),
    ('Bravo Drainage Unit', 'Flooding & Edge Stabilization', TRUE),
    ('Charlie Signage & Surface Team', 'Road Markings, Signage & Cracks', TRUE)
ON CONFLICT (team_name) DO NOTHING;
