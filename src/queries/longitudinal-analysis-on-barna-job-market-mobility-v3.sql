CREATE MATERIALIZED VIEW barna_job_market_mobility_2008_2021 AS
SELECT 
    sp.*, 
    st.family21, st.pro321, st.prot21, st.anc7521, st.anct21, st.dpro21, st.danc21, st.money21,
    st.family19, st.pro319, st.prot19, st.anc7519, st.anct19, st.dpro19, st.danc19, st.money19,
    st.family13, st.pro313, st.prot13, st.anc7513, st.anct13, st.dpro13, st.danc13, st.money13,
    st.family08, st.pro308, st.prot08, st.anc7508, st.anct08, st.dpro08, st.danc08, st.money08,

    sg.selfemployed21, sg.otheremployed21, sg.permanent21, sg.temporary21, 
    sg.transport21, sg.hostelry21, sg.services21, sg.entertainment21, sg.tourism21, sg.other21,
    sg.selfemployed19, sg.otheremployed19, sg.permanent19, sg.temporary19, 
    sg.transport19, sg.hostelry19, sg.services19, sg.entertainment19, sg.tourism19, sg.other19,
    sg.selfemployed13, sg.otheremployed13, sg.permanent13, sg.temporary13, 
    sg.transport13, sg.hostelry13, sg.services13, sg.entertainment13, sg.tourism13, sg.other13,
    sg.selfemployed08, sg.otheremployed08, sg.permanent08, sg.temporary08, 
    sg.transport08, sg.hostelry08, sg.services08, sg.entertainment08, sg.tourism08, sg.other08,

    sa.bcnc21, sa.bmac21, sa.provc21, sa.catc21, sa.espc21,
	sa.bcnc19, sa.bmac19, sa.provc19, sa.catc19, sa.espc19,
    sa.bcnc13, sa.bmac13, sa.provc13, sa.catc13, sa.espc13,
    sa.bcnc08, sa.bmac08, sa.provc08, sa.catc08, sa.espc08,

    se.enrollments21, se.enrollments19, se.enrollments13, se.enrollments08,
    
    ps.moneypension21, ps.moneypension19, ps.moneypension13, ps.moneypension08

FROM 
    sample_persons sp
LEFT JOIN 
    sample_tax st ON sp.ipf = st.ipf
LEFT JOIN 
    sample_groups sg ON sp.ipf = sg.ipf
LEFT JOIN 
    sample_areas sa ON sp.ipf = sa.ipf
LEFT JOIN 
    sample_enrollments se ON sp.ipf = se.ipf
LEFT JOIN 
    pension_summary ps ON sp.ipf = ps.ipf;

