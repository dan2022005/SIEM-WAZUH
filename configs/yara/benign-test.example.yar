rule SIEM_Lab_Benign_Test {
    strings:
        $marker = "SIEM_WAZUH_BENIGN_TEST_MARKER"
    condition:
        $marker
}
