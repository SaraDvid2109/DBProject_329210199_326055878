VARIANT_DETAILS_EXPR = """
    TRIM(
        COALESCE(p.p_brand, '') || ' ' || COALESCE(p.p_name, 'Unknown Product')
        || ' - ' || COALESCE(pv.v_color, '?')
        || ', Size ' || COALESCE(pv.v_size, '?')
    )
"""

EMPLOYEE_NAME_EXPR = """
    TRIM(COALESCE(e.first_name, '') || ' ' || COALESCE(e.last_name, ''))
"""
