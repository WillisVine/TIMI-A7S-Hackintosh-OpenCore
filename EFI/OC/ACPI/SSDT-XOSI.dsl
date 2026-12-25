DefinitionBlock ("", "SSDT", 2, "CORP", "A7SXOSI", 0x00001000)
{
    Method (XOSI, 1, NotSerialized)
    {
        If (_OSI ("Darwin"))
        {
            Return (One)
        }

        Return (Zero)
    }
}
