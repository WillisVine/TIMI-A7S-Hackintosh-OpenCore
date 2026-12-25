DefinitionBlock ("", "SSDT", 2, "CORP", "A7SNHG", 0x00001000)
{
    External (_SB_.PCI0.GPP0.PEGP._DSM, MethodObj)
    External (_SB_.PCI0.GPP0.PEGP._PS3, MethodObj)

    Device (NHG1)
    {
        Name (_HID, "NHG10000")
        Method (_STA, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Return (0x0F)
            }

            Return (Zero)
        }

        Method (_INI, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                If ((CondRefOf (\_SB.PCI0.GPP0.PEGP._DSM) && CondRefOf (\_SB.PCI0.GPP0.PEGP._PS3)))
                {
                    \_SB.PCI0.GPP0.PEGP._DSM (ToUUID ("a486d8f8-0bda-471b-a72b-6042a6b5bee0"), 0x0100, 0x1A, Buffer (0x04)
                    {
                        0x01, 0x00, 0x00, 0x03
                    })
                    \_SB.PCI0.GPP0.PEGP._PS3 ()
                }
            }
        }
    }
}
