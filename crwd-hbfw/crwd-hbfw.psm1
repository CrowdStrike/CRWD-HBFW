# CRWD-HBFW v2.0.0 - Self-contained WFP filter enumeration (no NtObjectManager dependency)

# C# P/Invoke definitions for Windows Filtering Platform (Fwpuclnt.dll)
$WfpInteropSource = @'
using System;
using System.Runtime.InteropServices;

namespace CrwdHbfw
{
    [Flags]
    public enum FirewallFilterFlags : uint
    {
        None            = 0x00000000,
        Persistent      = 0x00000001,
        Boottime        = 0x00000002,
        HasProviderContext = 0x00000004,
        ClearActionRight = 0x00000008,
        PermitIfCalloutUnregistered = 0x00000010,
        Disabled        = 0x00000020,
        Indexed         = 0x00000040
    }

    public enum FirewallMatchType : uint
    {
        Equal = 0,
        Greater = 1,
        Less = 2,
        GreaterOrEqual = 3,
        LessOrEqual = 4,
        Range = 5,
        FlagsAllSet = 6,
        FlagsAnySet = 7,
        FlagsNoneSet = 8,
        EqualCaseInsensitive = 9,
        NotEqual = 10,
        Prefix = 11,
        NotPrefix = 12
    }

    public enum FirewallActionType : uint
    {
        Block              = 0x00001001,
        Permit             = 0x00001002,
        CalloutTerminating = 0x00005003,
        CalloutInspection  = 0x00006004,
        CalloutUnknown     = 0x00004005,
        Continue           = 0x00002006,
        None               = 0x00000007,
        NoneNoMatch        = 0x00000008
    }

    public enum FirewallDataType : uint
    {
        Empty = 0,
        UInt8 = 1,
        UInt16 = 2,
        UInt32 = 3,
        UInt64 = 4,
        Int8 = 5,
        Int16 = 6,
        Int32 = 7,
        Int64 = 8,
        Float = 9,
        Double = 10,
        ByteArray16 = 11,
        ByteBlob = 12,
        Sid = 13,
        SecurityDescriptor = 14,
        TokenInformation = 15,
        TokenAccessInformation = 16,
        UnicodeString = 17,
        ByteArray6 = 18,
        BitmapIndex = 19,
        BitmapArray64 = 20,
        V4AddrMask = 100,
        V6AddrMask = 101,
        Range = 102
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct FWPM_DISPLAY_DATA0
    {
        [MarshalAs(UnmanagedType.LPWStr)]
        public string name;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string description;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWP_BYTE_BLOB
    {
        public int size;
        public IntPtr data;
    }

    [StructLayout(LayoutKind.Explicit)]
    public struct FWP_VALUE0_UNION
    {
        [FieldOffset(0)] public byte uint8;
        [FieldOffset(0)] public ushort uint16;
        [FieldOffset(0)] public uint uint32;
        [FieldOffset(0)] public IntPtr uint64;
        [FieldOffset(0)] public sbyte int8;
        [FieldOffset(0)] public short int16;
        [FieldOffset(0)] public int int32;
        [FieldOffset(0)] public IntPtr int64;
        [FieldOffset(0)] public float float32;
        [FieldOffset(0)] public IntPtr double64;
        [FieldOffset(0)] public IntPtr byteArray16;
        [FieldOffset(0)] public IntPtr byteBlob;
        [FieldOffset(0)] public IntPtr sid;
        [FieldOffset(0)] public IntPtr sd;
        [FieldOffset(0)] public IntPtr unicodeString;
        [FieldOffset(0)] public IntPtr byteArray6;
        [FieldOffset(0)] public IntPtr v4AddrMask;
        [FieldOffset(0)] public IntPtr v6AddrMask;
        [FieldOffset(0)] public IntPtr rangeValue;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWP_VALUE0
    {
        public FirewallDataType type;
        public FWP_VALUE0_UNION value;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWP_V4_ADDR_AND_MASK
    {
        public uint addr;
        public uint mask;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWP_V6_ADDR_AND_MASK
    {
        [MarshalAs(UnmanagedType.ByValArray, SizeConst = 16)]
        public byte[] addr;
        public byte prefixLength;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWP_RANGE0
    {
        public FWP_VALUE0 valueLow;
        public FWP_VALUE0 valueHigh;
    }

    [StructLayout(LayoutKind.Explicit)]
    public struct FWPM_ACTION0_UNION
    {
        [FieldOffset(0)] public Guid filterType;
        [FieldOffset(0)] public Guid calloutKey;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWPM_ACTION0
    {
        public FirewallActionType type;
        public FWPM_ACTION0_UNION action;
    }

    [StructLayout(LayoutKind.Explicit)]
    public struct FWPM_FILTER0_UNION
    {
        [FieldOffset(0)] public ulong rawContext;
        [FieldOffset(0)] public Guid providerContextKey;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct FWPM_FILTER0
    {
        public Guid filterKey;
        public FWPM_DISPLAY_DATA0 displayData;
        public FirewallFilterFlags flags;
        public IntPtr providerKey;
        public FWP_BYTE_BLOB providerData;
        public Guid layerKey;
        public Guid subLayerKey;
        public FWP_VALUE0 weight;
        public int numFilterConditions;
        public IntPtr filterCondition;
        public FWPM_ACTION0 action;
        public FWPM_FILTER0_UNION context;
        public IntPtr reserved;
        public ulong filterId;
        public FWP_VALUE0 effectiveWeight;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FWPM_FILTER_CONDITION0
    {
        public Guid fieldKey;
        public FirewallMatchType matchType;
        public FWP_VALUE0 conditionValue;
    }

    [StructLayout(LayoutKind.Sequential)]
    public class FWPM_SESSION0
    {
        public Guid sessionKey;
        public FWPM_DISPLAY_DATA0 displayData;
        public uint flags;
        public int txnWaitTimeoutInMSec;
        public int processId;
        public IntPtr sid;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string username;
        [MarshalAs(UnmanagedType.Bool)]
        public bool kernelMode;
    }

    public static class WfpNative
    {
        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern uint FwpmEngineOpen0(
            [MarshalAs(UnmanagedType.LPWStr)] string serverName,
            uint authnService,
            IntPtr authIdentity,
            FWPM_SESSION0 session,
            out IntPtr engineHandle
        );

        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern uint FwpmFilterCreateEnumHandle0(
            IntPtr engineHandle,
            IntPtr enumTemplate,
            out IntPtr enumHandle
        );

        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern uint FwpmFilterEnum0(
            IntPtr engineHandle,
            IntPtr enumHandle,
            uint numEntriesRequested,
            out IntPtr entries,
            out uint numEntriesReturned
        );

        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern uint FwpmFilterDestroyEnumHandle0(
            IntPtr engineHandle,
            IntPtr enumHandle
        );

        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern uint FwpmEngineClose0(IntPtr engineHandle);

        [DllImport("Fwpuclnt.dll", CharSet = CharSet.Unicode)]
        public static extern void FwpmFreeMemory0(ref IntPtr p);

        public static string ReadValueAsString(FWP_VALUE0 val)
        {
            switch (val.type)
            {
                case FirewallDataType.UInt8:
                    return val.value.uint8.ToString();
                case FirewallDataType.UInt16:
                    return val.value.uint16.ToString();
                case FirewallDataType.UInt32:
                    return val.value.uint32.ToString();
                case FirewallDataType.UInt64:
                    if (val.value.uint64 != IntPtr.Zero)
                        return ((ulong)Marshal.ReadInt64(val.value.uint64)).ToString();
                    return "0";
                case FirewallDataType.Int8:
                    return val.value.int8.ToString();
                case FirewallDataType.Int16:
                    return val.value.int16.ToString();
                case FirewallDataType.Int32:
                    return val.value.int32.ToString();
                case FirewallDataType.Int64:
                    if (val.value.int64 != IntPtr.Zero)
                        return Marshal.ReadInt64(val.value.int64).ToString();
                    return "0";
                case FirewallDataType.ByteBlob:
                    if (val.value.byteBlob != IntPtr.Zero)
                    {
                        var blob = Marshal.PtrToStructure<FWP_BYTE_BLOB>(val.value.byteBlob);
                        if (blob.size > 0 && blob.data != IntPtr.Zero)
                        {
                            // Try interpreting as Unicode string (common for AppId)
                            if (blob.size >= 2 && blob.size % 2 == 0)
                            {
                                string s = Marshal.PtrToStringUni(blob.data, blob.size / 2);
                                if (s != null) return s.TrimEnd('\0');
                            }
                            byte[] bytes = new byte[blob.size];
                            Marshal.Copy(blob.data, bytes, 0, blob.size);
                            return BitConverter.ToString(bytes);
                        }
                    }
                    return "";
                case FirewallDataType.UnicodeString:
                    if (val.value.unicodeString != IntPtr.Zero)
                        return Marshal.PtrToStringUni(val.value.unicodeString) ?? "";
                    return "";
                case FirewallDataType.V4AddrMask:
                    if (val.value.v4AddrMask != IntPtr.Zero)
                    {
                        var v4 = Marshal.PtrToStructure<FWP_V4_ADDR_AND_MASK>(val.value.v4AddrMask);
                        byte[] addrBytes = BitConverter.GetBytes(v4.addr);
                        Array.Reverse(addrBytes);
                        var addr = new System.Net.IPAddress(addrBytes);
                        byte[] maskBytes = BitConverter.GetBytes(v4.mask);
                        Array.Reverse(maskBytes);
                        // Count prefix length from mask
                        uint m = v4.mask;
                        int prefix = 0;
                        for (int i = 31; i >= 0; i--)
                        {
                            if ((m & (1u << i)) != 0) prefix++;
                            else break;
                        }
                        if (prefix == 32) return addr.ToString();
                        return addr.ToString() + "/" + prefix.ToString();
                    }
                    return "";
                case FirewallDataType.V6AddrMask:
                    if (val.value.v6AddrMask != IntPtr.Zero)
                    {
                        var v6 = Marshal.PtrToStructure<FWP_V6_ADDR_AND_MASK>(val.value.v6AddrMask);
                        var addr6 = new System.Net.IPAddress(v6.addr);
                        if (v6.prefixLength == 128) return addr6.ToString();
                        return addr6.ToString() + "/" + v6.prefixLength.ToString();
                    }
                    return "";
                case FirewallDataType.ByteArray16:
                    if (val.value.byteArray16 != IntPtr.Zero)
                    {
                        byte[] b16 = new byte[16];
                        Marshal.Copy(val.value.byteArray16, b16, 0, 16);
                        // Likely IPv6 address
                        var ip6 = new System.Net.IPAddress(b16);
                        return ip6.ToString();
                    }
                    return "";
                case FirewallDataType.ByteArray6:
                    if (val.value.byteArray6 != IntPtr.Zero)
                    {
                        byte[] b6 = new byte[6];
                        Marshal.Copy(val.value.byteArray6, b6, 0, 6);
                        return string.Join(":", Array.ConvertAll(b6, b => b.ToString("X2")));
                    }
                    return "";
                case FirewallDataType.Range:
                    if (val.value.rangeValue != IntPtr.Zero)
                    {
                        var range = Marshal.PtrToStructure<FWP_RANGE0>(val.value.rangeValue);
                        return ReadValueAsString(range.valueLow) + "-" + ReadValueAsString(range.valueHigh);
                    }
                    return "";
                default:
                    return val.type.ToString() + ":" + val.value.uint32.ToString();
            }
        }

        public static string GetActionTypeName(FirewallActionType actionType)
        {
            switch (actionType)
            {
                case FirewallActionType.Block: return "Block";
                case FirewallActionType.Permit: return "Permit";
                case FirewallActionType.CalloutTerminating: return "CalloutTerminating";
                case FirewallActionType.CalloutInspection: return "CalloutInspection";
                case FirewallActionType.CalloutUnknown: return "CalloutUnknown";
                case FirewallActionType.Continue: return "Continue";
                case FirewallActionType.None: return "None";
                case FirewallActionType.NoneNoMatch: return "NoneNoMatch";
                default: return actionType.ToString();
            }
        }

        public static string GetFlagsString(FirewallFilterFlags flags)
        {
            if (flags == FirewallFilterFlags.None) return "None";
            var parts = new System.Collections.Generic.List<string>();
            if ((flags & FirewallFilterFlags.Persistent) != 0) parts.Add("Persistent");
            if ((flags & FirewallFilterFlags.Boottime) != 0) parts.Add("BootTime");
            if ((flags & FirewallFilterFlags.HasProviderContext) != 0) parts.Add("HasProviderContext");
            if ((flags & FirewallFilterFlags.ClearActionRight) != 0) parts.Add("ClearActionRight");
            if ((flags & FirewallFilterFlags.PermitIfCalloutUnregistered) != 0) parts.Add("PermitIfCalloutUnregistered");
            if ((flags & FirewallFilterFlags.Disabled) != 0) parts.Add("Disabled");
            if ((flags & FirewallFilterFlags.Indexed) != 0) parts.Add("Indexed");
            return string.Join(", ", parts);
        }

        // Wrapper methods — keeps Marshal usage out of the PowerShell layer.
        // P/Invoke into WFP native APIs requires Marshal; these helpers contain
        // the unmanaged memory operations inside C# where they belong.
        public static int SizeOfCondition()
        {
            return Marshal.SizeOf(typeof(FWPM_FILTER_CONDITION0));
        }
        public static IntPtr ReadPtrAt(IntPtr array, int index)
        {
            return Marshal.ReadIntPtr(IntPtr.Add(array, index * Marshal.SizeOf(typeof(IntPtr))));
        }
        public static FWPM_FILTER0 MarshalFilter(IntPtr ptr)
        {
            return (FWPM_FILTER0)Marshal.PtrToStructure(ptr, typeof(FWPM_FILTER0));
        }
        public static Guid MarshalGuid(IntPtr ptr)
        {
            return (Guid)Marshal.PtrToStructure(ptr, typeof(Guid));
        }
        public static FWPM_FILTER_CONDITION0 MarshalCondition(IntPtr ptr)
        {
            return (FWPM_FILTER_CONDITION0)Marshal.PtrToStructure(ptr, typeof(FWPM_FILTER_CONDITION0));
        }
    }
}
'@

if (-not ([System.Management.Automation.PSTypeName]'CrwdHbfw.WfpNative').Type) {
    Add-Type -TypeDefinition $WfpInteropSource -Language CSharp -ErrorAction Stop
}

# GUID-to-FieldKeyName lookup table (from Windows SDK / NtObjectManager source)
$script:ConditionGuidMap = @{
    'f6e63dce-1f4b-4c6b-b6ef-1165e71f8ee7' = 'FWPM_CONDITION_INTERFACE_MAC_ADDRESS'
    'd999e981-7948-4c83-b742-c84e3b678f8f' = 'FWPM_CONDITION_MAC_LOCAL_ADDRESS'
    '408f2ed4-3a70-4b4d-92a6-415ac20e2f12' = 'FWPM_CONDITION_MAC_REMOTE_ADDRESS'
    'fd08948d-a219-4d52-bb98-1a5540ee7b4e' = 'FWPM_CONDITION_ETHER_TYPE'
    '938eab21-3618-4e64-9ca5-2141ebda1ca2' = 'FWPM_CONDITION_VLAN_ID'
    'dc04843c-79e6-4e44-a025-65b9bb0f9f94' = 'FWPM_CONDITION_VSWITCH_TENANT_NETWORK_ID'
    'db7bb42b-2dac-4cd4-a59a-e0bdce1e6834' = 'FWPM_CONDITION_NDIS_PORT'
    'cb31cef1-791d-473b-89d1-61c5984304a0' = 'FWPM_CONDITION_NDIS_MEDIA_TYPE'
    '34c79823-c229-44f2-b83c-74020882ae77' = 'FWPM_CONDITION_NDIS_PHYSICAL_MEDIA_TYPE'
    '7bc43cbf-37ba-45f1-b74a-82ff518eeb10' = 'FWPM_CONDITION_L2_FLAGS'
    'cc31355c-3073-4ffb-a14f-79415cb1ead1' = 'FWPM_CONDITION_MAC_LOCAL_ADDRESS_TYPE'
    '027fedb4-f1c1-4030-b564-ee777fd867ea' = 'FWPM_CONDITION_MAC_REMOTE_ADDRESS_TYPE'
    '71bc78fa-f17c-4997-a602-6abb261f351c' = 'FWPM_CONDITION_ALE_PACKAGE_ID'
    '7b795451-f1f6-4d05-b7cb-21779d802336' = 'FWPM_CONDITION_MAC_SOURCE_ADDRESS'
    '04ea2a93-858c-4027-b613-b43180c7859e' = 'FWPM_CONDITION_MAC_DESTINATION_ADDRESS'
    '5c1b72e4-299e-4437-a298-bc3f014b3dc2' = 'FWPM_CONDITION_MAC_SOURCE_ADDRESS_TYPE'
    'ae052932-ef42-4e99-b129-f3b3139e34f7' = 'FWPM_CONDITION_MAC_DESTINATION_ADDRESS_TYPE'
    'a6afef91-3df4-4730-a214-f5426aebf821' = 'FWPM_CONDITION_IP_SOURCE_PORT'
    'ce6def45-60fb-4a7b-a304-af30a117000e' = 'FWPM_CONDITION_IP_DESTINATION_PORT'
    'c4a414ba-437b-4de6-9946-d99c1b95b312' = 'FWPM_CONDITION_VSWITCH_ID'
    '11d48b4b-e77a-40b4-9155-392c906c2608' = 'FWPM_CONDITION_VSWITCH_NETWORK_TYPE'
    '7f4ef24b-b2c1-4938-ba33-a1ecbed512ba' = 'FWPM_CONDITION_VSWITCH_SOURCE_INTERFACE_ID'
    '8ed48be4-c926-49f6-a4f6-ef3030e3fc16' = 'FWPM_CONDITION_VSWITCH_DESTINATION_INTERFACE_ID'
    '9c2a9ec2-9fc6-42bc-bdd8-406d4da0be64' = 'FWPM_CONDITION_VSWITCH_SOURCE_VM_ID'
    '6106aace-4de1-4c84-9671-3637f8bcf731' = 'FWPM_CONDITION_VSWITCH_DESTINATION_VM_ID'
    'e6b040a2-edaf-4c36-908b-f2f58ae43807' = 'FWPM_CONDITION_VSWITCH_SOURCE_INTERFACE_TYPE'
    'fa9b3f06-2f1a-4c57-9e68-a7098b28dbfe' = 'FWPM_CONDITION_VSWITCH_DESTINATION_INTERFACE_TYPE'
    '37a57699-5883-4963-92b8-3e704688b0ad' = 'FWPM_CONDITION_ALE_SECURITY_ATTRIBUTE_FQBN_VALUE'
    '37a57700-5884-4964-92b8-3e704688b0ad' = 'FWPM_CONDITION_IPSEC_SECURITY_REALM_ID'
    'b1277b9a-b781-40fc-9671-e5f1b989f34e' = 'FWPM_CONDITION_ALE_EFFECTIVE_NAME'
    'd9ee00de-c1ef-4617-bfe3-ffd8f5a08957' = 'FWPM_CONDITION_IP_LOCAL_ADDRESS'
    'b235ae9a-1d64-49b8-a44c-5ff3d9095045' = 'FWPM_CONDITION_IP_REMOTE_ADDRESS'
    'ae96897e-2e94-4bc9-b313-b27ee80e574d' = 'FWPM_CONDITION_IP_SOURCE_ADDRESS'
    '2d79133b-b390-45c6-8699-acaceaafed33' = 'FWPM_CONDITION_IP_DESTINATION_ADDRESS'
    '6ec7f6c4-376b-45d7-9e9c-d337cedcd237' = 'FWPM_CONDITION_IP_LOCAL_ADDRESS_TYPE'
    '1ec1b7c9-4eea-4f5e-b9ef-76beaaaf17ee' = 'FWPM_CONDITION_IP_DESTINATION_ADDRESS_TYPE'
    'eabe448a-a711-4d64-85b7-3f76b65299c7' = 'FWPM_CONDITION_IP_NEXTHOP_ADDRESS'
    '4cd62a49-59c3-4969-b7f3-bda5d32890a4' = 'FWPM_CONDITION_IP_LOCAL_INTERFACE'
    '618a9b6d-386b-4136-ad6e-b51587cfb1cd' = 'FWPM_CONDITION_IP_ARRIVAL_INTERFACE'
    '89f990de-e798-4e6d-ab76-7c9558292e6f' = 'FWPM_CONDITION_ARRIVAL_INTERFACE_TYPE'
    '511166dc-7a8c-4aa7-b533-95ab59fb0340' = 'FWPM_CONDITION_ARRIVAL_TUNNEL_TYPE'
    'cc088db3-1792-4a71-b0f9-037d21cd828b' = 'FWPM_CONDITION_ARRIVAL_INTERFACE_INDEX'
    'ef8a6122-0577-45a7-9aaf-825fbeb4fb95' = 'FWPM_CONDITION_NEXTHOP_SUB_INTERFACE_INDEX'
    '93ae8f5b-7f6f-4719-98c8-14e97429ef04' = 'FWPM_CONDITION_IP_NEXTHOP_INTERFACE'
    '97537c6c-d9a3-4767-a381-e942675cd920' = 'FWPM_CONDITION_NEXTHOP_INTERFACE_TYPE'
    '72b1a111-987b-4720-99dd-c7c576fa2d4c' = 'FWPM_CONDITION_NEXTHOP_TUNNEL_TYPE'
    '138e6888-7ab8-4d65-9ee8-0591bcf6a494' = 'FWPM_CONDITION_NEXTHOP_INTERFACE_INDEX'
    '46ea1551-2255-492b-8019-aabeee349f40' = 'FWPM_CONDITION_ORIGINAL_PROFILE_ID'
    'ab3033c9-c0e3-4759-937d-5758c65d4ae3' = 'FWPM_CONDITION_CURRENT_PROFILE_ID'
    '4ebf7562-9f18-4d06-9941-a7a625744d71' = 'FWPM_CONDITION_LOCAL_INTERFACE_PROFILE_ID'
    'cdfe6aab-c083-4142-8679-c08f95329c61' = 'FWPM_CONDITION_ARRIVAL_INTERFACE_PROFILE_ID'
    'd7ff9a56-cdaa-472b-84db-d23963c1d1bf' = 'FWPM_CONDITION_NEXTHOP_INTERFACE_PROFILE_ID'
    '11205e8c-11ae-457a-8a44-477026dd764a' = 'FWPM_CONDITION_REAUTHORIZE_REASON'
    '076dfdbe-c56c-4f72-ae8a-2cfe7e5c8286' = 'FWPM_CONDITION_ORIGINAL_ICMP_TYPE'
    'da50d5c8-fa0d-4c89-b032-6e62136d1e96' = 'FWPM_CONDITION_IP_PHYSICAL_ARRIVAL_INTERFACE'
    'f09bd5ce-5150-48be-b098-c25152fb1f92' = 'FWPM_CONDITION_IP_PHYSICAL_NEXTHOP_INTERFACE'
    'cce68d5e-053b-43a8-9a6f-33384c28e4f6' = 'FWPM_CONDITION_INTERFACE_QUARANTINE_EPOCH'
    'daf8cd14-e09e-4c93-a5ae-c5c13b73ffca' = 'FWPM_CONDITION_INTERFACE_TYPE'
    '77a40437-8779-4868-a261-f5a902f1c0cd' = 'FWPM_CONDITION_TUNNEL_TYPE'
    '1076b8a5-6323-4c5e-9810-e8d3fc9e6136' = 'FWPM_CONDITION_IP_FORWARD_INTERFACE'
    '3971ef2b-623e-4f9a-8cb1-6e79b806b9a7' = 'FWPM_CONDITION_IP_PROTOCOL'
    '0c1ba1af-5765-453f-af22-a8f791ac775b' = 'FWPM_CONDITION_IP_LOCAL_PORT'
    'c35a604d-d22b-4e1a-91b4-68f674ee674b' = 'FWPM_CONDITION_IP_REMOTE_PORT'
    '4672a468-8a0a-4202-abb4-849e92e66809' = 'FWPM_CONDITION_EMBEDDED_LOCAL_ADDRESS_TYPE'
    '77ee4b39-3273-4671-b63b-ab6feb66eeb6' = 'FWPM_CONDITION_EMBEDDED_REMOTE_ADDRESS'
    '07784107-a29e-4c7b-9ec7-29c44afafdbc' = 'FWPM_CONDITION_EMBEDDED_PROTOCOL'
    'bfca394d-acdb-484e-b8e6-2aff79757345' = 'FWPM_CONDITION_EMBEDDED_LOCAL_PORT'
    'cae4d6a1-2968-40ed-a4ce-547160dda88d' = 'FWPM_CONDITION_EMBEDDED_REMOTE_PORT'
    '632ce23b-5167-435c-86d7-e903684aa80c' = 'FWPM_CONDITION_FLAGS'
    '8784c146-ca97-44d6-9fd1-19fb1840cbf7' = 'FWPM_CONDITION_DIRECTION'
    '667fd755-d695-434a-8af5-d3835a1259bc' = 'FWPM_CONDITION_INTERFACE_INDEX'
    '0cd42473-d621-4be3-ae8c-72a348d283e1' = 'FWPM_CONDITION_SUB_INTERFACE_INDEX'
    '2311334d-c92d-45bf-9496-edf447820e2d' = 'FWPM_CONDITION_SOURCE_INTERFACE_INDEX'
    '055edd9d-acd2-4361-8dab-f9525d97662f' = 'FWPM_CONDITION_SOURCE_SUB_INTERFACE_INDEX'
    '35cf6522-4139-45ee-a0d5-67b80949d879' = 'FWPM_CONDITION_DESTINATION_INTERFACE_INDEX'
    '2b7d4399-d4c7-4738-a2f5-e994b43da388' = 'FWPM_CONDITION_DESTINATION_SUB_INTERFACE_INDEX'
    'd78e1e87-8644-4ea5-9437-d809ecefc971' = 'FWPM_CONDITION_ALE_APP_ID'
    '0e6cd086-e1fb-4212-842f-8a9f993fb3f6' = 'FWPM_CONDITION_ALE_ORIGINAL_APP_ID'
    'af043a0a-b34d-4f86-979c-c90371af6e66' = 'FWPM_CONDITION_ALE_USER_ID'
    'f63073b7-0189-4ab0-95a4-6123cbfab862' = 'FWPM_CONDITION_ALE_REMOTE_USER_ID'
    '1aa47f51-7f93-4508-a271-81abb00c9cab' = 'FWPM_CONDITION_ALE_REMOTE_MACHINE_ID'
    '1c974776-7182-46e9-afd3-b02910e30334' = 'FWPM_CONDITION_ALE_PROMISCUOUS_MODE'
    'b9f4e088-cb98-4efb-a2c7-ad07332643db' = 'FWPM_CONDITION_ALE_SIO_FIREWALL_SYSTEM_PORT'
    'b482d227-1979-4a98-8044-18bbe6237542' = 'FWPM_CONDITION_ALE_REAUTH_REASON'
    '46275a9d-c03f-4d77-b784-1c57f4d02753' = 'FWPM_CONDITION_ALE_NAP_CONTEXT'
    '35d0ea0e-15ca-492b-900e-97fd46352cce' = 'FWPM_CONDITION_KM_AUTH_NAP_CONTEXT'
    '9bf0ee66-06c9-41b9-84da-288cb43af51f' = 'FWPM_CONDITION_REMOTE_USER_TOKEN'
    '7c9c7d9f-0075-4d35-a0d1-8311c4cf6af1' = 'FWPM_CONDITION_RPC_IF_UUID'
    'eabfd9b7-1262-4a2e-adaa-5f96f6fe326d' = 'FWPM_CONDITION_RPC_IF_VERSION'
    '238a8a32-3199-467d-871c-272621ab3896' = 'FWPM_CONDITION_RPC_IF_FLAG'
    'ff2e7b4d-3112-4770-b636-4d24ae3a6af2' = 'FWPM_CONDITION_DCOM_APP_ID'
    'd024de4d-deaa-4317-9c85-e40ef6e140c3' = 'FWPM_CONDITION_IMAGE_NAME'
    '2717bc74-3a35-4ce7-b7ef-c838fabdec45' = 'FWPM_CONDITION_RPC_PROTOCOL'
    'daba74ab-0d67-43e7-986e-75b84f82f594' = 'FWPM_CONDITION_RPC_AUTH_TYPE'
    'e5a0aed5-59ac-46ea-be05-a5f05ecf446e' = 'FWPM_CONDITION_RPC_AUTH_LEVEL'
    '0d306ef0-e974-4f74-b5c7-591b0da7d562' = 'FWPM_CONDITION_SEC_ENCRYPT_ALGORITHM'
    '4772183b-ccf8-4aeb-bce1-c6c6161c8fe4' = 'FWPM_CONDITION_SEC_KEY_SIZE'
    '03a629cb-6e52-49f8-9c41-5709633c09cf' = 'FWPM_CONDITION_IP_LOCAL_ADDRESS_V4'
    '2381be84-7524-45b3-a05b-1e637d9c7a6a' = 'FWPM_CONDITION_IP_LOCAL_ADDRESS_V6'
    '1bd0741d-e3df-4e24-8634-762046eef6eb' = 'FWPM_CONDITION_PIPE'
    '1febb610-3bcc-45e1-bc36-2e067e2cb186' = 'FWPM_CONDITION_IP_REMOTE_ADDRESS_V4'
    '246e1d8c-8bee-4018-9b98-31d4582f3361' = 'FWPM_CONDITION_IP_REMOTE_ADDRESS_V6'
    'e31180a8-bbbd-4d14-a65e-7157b06233bb' = 'FWPM_CONDITION_PROCESS_WITH_RPC_IF_UUID'
    'dccea0b9-0886-4360-9c6a-ab043a24fba9' = 'FWPM_CONDITION_RPC_EP_VALUE'
    '218b814a-0a39-49b8-8e71-c20c39c7dd2e' = 'FWPM_CONDITION_RPC_EP_FLAGS'
    'c228fc1e-403a-4478-be05-c9baa4c05ace' = 'FWPM_CONDITION_CLIENT_TOKEN'
    'b605a225-c3b3-48c7-9833-7aefa9527546' = 'FWPM_CONDITION_RPC_SERVER_NAME'
    '8090f645-9ad5-4e3b-9f9f-8023ca097909' = 'FWPM_CONDITION_RPC_SERVER_PORT'
    '40953fe2-8565-4759-8488-1771b4b4b5db' = 'FWPM_CONDITION_RPC_PROXY_AUTH_TYPE'
    'a3ec00c7-05f4-4df7-91f2-5f60d91ff443' = 'FWPM_CONDITION_CLIENT_CERT_KEY_LENGTH'
    'c491ad5e-f882-4283-b916-436b103ff4ad' = 'FWPM_CONDITION_CLIENT_CERT_OID'
    '206e9996-490e-40cf-b831-b38641eb6fcb' = 'FWPM_CONDITION_NET_EVENT_TYPE'
    '9b539082-eb90-4186-a6cc-de5b63235016' = 'FWPM_CONDITION_PEER_NAME'
    'f68166fd-0682-4c89-b8f5-86436c7ef9b7' = 'FWPM_CONDITION_REMOTE_ID'
    'eb458cd5-da7b-4ef9-8d43-7b0a840332f2' = 'FWPM_CONDITION_AUTHENTICATION_TYPE'
    'ff0f5f49-0ceb-481b-8638-1479791f3f2c' = 'FWPM_CONDITION_KM_TYPE'
    'feef4582-ef8f-4f7b-858b-9077d122de47' = 'FWPM_CONDITION_KM_MODE'
    'ad37dee3-722f-45cc-a4e3-068048124452' = 'FWPM_CONDITION_IPSEC_POLICY_KEY'
    'f64fc6d1-f9cb-43d2-8a5f-e13bc894f265' = 'FWPM_CONDITION_QM_MODE'
    '35a791ab-04ac-4ff2-a6bb-da6cfac71806' = 'FWPM_CONDITION_COMPARTMENT_ID'
    '678f4deb-45af-4882-93fe-19d4729d9834' = 'FWPM_CONDITION_RESERVED0'
    'd818f827-5c69-48eb-bf80-d86b17755f97' = 'FWPM_CONDITION_RESERVED1'
    '53d4123d-e15b-4e84-b7a8-dce16f7b62d9' = 'FWPM_CONDITION_RESERVED2'
    '7f6e8ca3-6606-4932-97c7-e1f20710af3b' = 'FWPM_CONDITION_RESERVED3'
    '5f58e642-b937-495e-a94b-f6b051a49250' = 'FWPM_CONDITION_RESERVED4'
    '9ba8f6cd-f77c-43e6-8847-11939dc5db5a' = 'FWPM_CONDITION_RESERVED5'
    'f13d84bd-59d5-44c4-8817-5ecdae1805bd' = 'FWPM_CONDITION_RESERVED6'
    '65a0f930-45dd-4983-aa33-efc7b611af08' = 'FWPM_CONDITION_RESERVED7'
    '4f424974-0c12-4816-9b47-9a547db39a32' = 'FWPM_CONDITION_RESERVED8'
    'ce78e10f-13ff-4c70-8643-36ad1879afa3' = 'FWPM_CONDITION_RESERVED9'
    'b979e282-d621-4c8c-b184-b105a61c36ce' = 'FWPM_CONDITION_RESERVED10'
    '2d62ee4d-023d-411f-9582-43acbb795975' = 'FWPM_CONDITION_RESERVED11'
    'a3677c32-7e35-4ddc-93da-e8c33fc923c7' = 'FWPM_CONDITION_RESERVED12'
    '335a3e90-84aa-42f5-9e6f-59309536a44c' = 'FWPM_CONDITION_RESERVED13'
    '30e44da2-2f1a-4116-a559-f907de83604a' = 'FWPM_CONDITION_RESERVED14'
    'bab8340f-afe0-43d1-80d8-5ca456962de3' = 'FWPM_CONDITION_RESERVED15'
}

# FWPM_CONDITION_FLAGS bit value-to-name mapping (FirewallConditionFlags enum)
$script:FlagsConditionMap = [ordered]@{
    0x00000001 = 'IsLoopback'
    0x00000002 = 'IsIPSecSecured'
    0x00000004 = 'IsReauthorize'
    0x00000008 = 'IsWildcardBind'
    0x00000010 = 'IsRawEndpoint'
    0x00000020 = 'IsFragment'
    0x00000040 = 'IsFragmentGroup'
    0x00000080 = 'IsIPSecNATTReclassify'
    0x00000100 = 'RequiresALEClassify'
    0x00000200 = 'IsImplicitBind'
    0x00000400 = 'IsReassembled'
    0x00004000 = 'IsNameAppSpecified'
    0x00008000 = 'IsPromiscuous'
    0x00010000 = 'IsAuthFW'
    0x00020000 = 'IsReclassify'
    0x00040000 = 'IsOutboundPassThru'
    0x00080000 = 'IsInboundPassThru'
    0x00100000 = 'IsConnectionRedirected'
    0x00200000 = 'IsProxyConnection'
    0x00400000 = 'IsAppContainerLoopback'
    0x00800000 = 'IsNonAppContainerLoopback'
    0x01000000 = 'IsReserved'
    0x02000000 = 'IsHonoringPolicyAuthorize'
}

# IP_PROTOCOL value-to-name mapping
$script:ProtocolMap = @{
    '1'   = 'IcmpV4'
    '2'   = 'Igmp'
    '6'   = 'Tcp'
    '17'  = 'Udp'
    '41'  = 'IPv6'
    '43'  = 'IPv6RoutingHeader'
    '44'  = 'IPv6FragmentHeader'
    '47'  = 'Gre'
    '58'  = 'IcmpV6'
    '59'  = 'IPv6NoNextHeader'
    '60'  = 'IPv6DestinationOptions'
    '112' = 'Vrrp'
    '113' = 'Pgm'
    '115' = 'L2tp'
}

# Specialize a condition value string based on the condition name
function Resolve-ConditionValue {
    param([string]$FieldKeyName, [string]$RawValue)

    if ($FieldKeyName -eq 'FWPM_CONDITION_IP_PROTOCOL' -or $FieldKeyName -eq 'FWPM_CONDITION_EMBEDDED_PROTOCOL') {
        if ($script:ProtocolMap.ContainsKey($RawValue)) {
            return $script:ProtocolMap[$RawValue]
        }
    }

    if ($FieldKeyName -eq 'FWPM_CONDITION_FLAGS') {
        $intVal = [uint32]0
        if ([uint32]::TryParse($RawValue, [ref]$intVal) -and $intVal -gt 0) {
            $names = @()
            foreach ($bit in $script:FlagsConditionMap.Keys) {
                if (($intVal -band $bit) -ne 0) {
                    $names += $script:FlagsConditionMap[$bit]
                }
            }
            if ($names.Count -gt 0) { return $names -join '|' }
        }
    }

    return $RawValue
}

# Helper: parse a single conditionValue XML node into a string representation
function Read-WfpXmlConditionValue {
    param($ConditionValue)

    switch ($ConditionValue.type) {
        'FWP_UINT8' { return $ConditionValue.uint8 }
        'FWP_UINT16' { return $ConditionValue.uint16 }
        'FWP_UINT32' { return $ConditionValue.uint32 }
        'FWP_UINT64' { return $ConditionValue.uint64 }
        'FWP_BYTE_BLOB_TYPE' { return $ConditionValue.byteBlob.asString }
        'FWP_BYTE_ARRAY16_TYPE' { return $ConditionValue.byteArray16 }
        'FWP_V4_ADDR_MASK' {
            $addr = $ConditionValue.v4AddrMask.addr
            $mask = $ConditionValue.v4AddrMask.mask
            return "$addr/$mask"
        }
        'FWP_V6_ADDR_MASK' {
            $addr = $ConditionValue.v6AddrMask.addr
            $prefix = $ConditionValue.v6AddrMask.prefixLength
            if ($prefix -eq '128') { return $addr }
            return "$addr/$prefix"
        }
        'FWP_RANGE_TYPE' {
            $low = Read-WfpXmlConditionValue -ConditionValue $ConditionValue.rangeValue.valueLow
            $high = Read-WfpXmlConditionValue -ConditionValue $ConditionValue.rangeValue.valueHigh
            return "$low-$high"
        }
        'FWP_SECURITY_DESCRIPTOR_TYPE' { return $ConditionValue.sd }
        'FWP_SID' { return $ConditionValue.sid }
        'FWP_EMPTY' { return '' }
        default { return "$($ConditionValue.type):$($ConditionValue.InnerText.Trim())" }
    }
}

# Enumerate all WFP filters by parsing output of 'netsh wfp show filters'
function Get-WfpFiltersXml {
    [CmdletBinding()]
    param()

    $tempFile = Join-Path $env:TEMP "crwd-hbfw-$([System.Guid]::NewGuid().ToString('N')).xml"
    try {
        Write-Verbose "Get-WfpFiltersXml: Running: netsh wfp show filters file=$tempFile"
        $netshOutput = & netsh wfp show filters file="$tempFile" 2>&1
        if (-not (Test-Path $tempFile)) {
            throw "netsh wfp show filters failed to produce output. netsh said: $netshOutput"
        }

        [xml]$xml = Get-Content -Path $tempFile -Raw -Encoding UTF8

        foreach ($item in $xml.wfpdiag.filters.item) {
            $filterName = $item.displayData.name

            # Build flags string in the same canonical order as the C# GetFlagsString method
            $flagItems = @($item.flags.item)
            $flagParts = [System.Collections.Generic.List[string]]::new()
            if ($flagItems -contains 'FWPM_FILTER_FLAG_PERSISTENT') { $flagParts.Add('Persistent') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_BOOTTIME') { $flagParts.Add('BootTime') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_HAS_PROVIDER_CONTEXT') { $flagParts.Add('HasProviderContext') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_CLEAR_ACTION_RIGHT') { $flagParts.Add('ClearActionRight') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_PERMIT_IF_CALLOUT_UNREGISTERED') { $flagParts.Add('PermitIfCalloutUnregistered') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_DISABLED') { $flagParts.Add('Disabled') }
            if ($flagItems -contains 'FWPM_FILTER_FLAG_INDEXED') { $flagParts.Add('Indexed') }
            $flags = if ($flagParts.Count -eq 0) { 'None' } else { $flagParts -join ', ' }

            # Map action type string
            $actionType = switch ($item.action.type) {
                'FWP_ACTION_PERMIT' { 'Permit' }
                'FWP_ACTION_BLOCK' { 'Block' }
                'FWP_ACTION_CALLOUT_TERMINATING' { 'CalloutTerminating' }
                'FWP_ACTION_CALLOUT_INSPECTION' { 'CalloutInspection' }
                'FWP_ACTION_CALLOUT_UNKNOWN' { 'CalloutUnknown' }
                default { $item.action.type }
            }

            $filterId = [uint64]$item.filterId
            $effectiveWeight = $item.effectiveWeight.uint64

            # Parse filter conditions
            $conditions = @()
            if ($item.filterCondition -and $item.filterCondition.item) {
                foreach ($cond in @($item.filterCondition.item)) {
                    $fieldKeyName = $cond.fieldKey

                    $matchType = switch ($cond.matchType) {
                        'FWP_MATCH_EQUAL' { 'Equal' }
                        'FWP_MATCH_NOT_EQUAL' { 'NotEqual' }
                        'FWP_MATCH_GREATER' { 'Greater' }
                        'FWP_MATCH_LESS' { 'Less' }
                        'FWP_MATCH_GREATER_OR_EQUAL' { 'GreaterOrEqual' }
                        'FWP_MATCH_LESS_OR_EQUAL' { 'LessOrEqual' }
                        'FWP_MATCH_RANGE' { 'Range' }
                        'FWP_MATCH_FLAGS_ALL_SET' { 'FlagsAllSet' }
                        'FWP_MATCH_FLAGS_ANY_SET' { 'FlagsAnySet' }
                        'FWP_MATCH_FLAGS_NONE_SET' { 'FlagsNoneSet' }
                        'FWP_MATCH_PREFIX' { 'Prefix' }
                        'FWP_MATCH_NOT_PREFIX' { 'NotPrefix' }
                        default { $cond.matchType }
                    }

                    $rawValue = Read-WfpXmlConditionValue -ConditionValue $cond.conditionValue
                    $value = Resolve-ConditionValue -FieldKeyName $fieldKeyName -RawValue $rawValue

                    $conditions += [PSCustomObject]@{
                        FieldKeyName = $fieldKeyName
                        MatchType    = $matchType
                        Value        = $value
                    }
                }
            }

            [PSCustomObject]@{
                Name            = $filterName
                ProviderKey     = $item.providerKey
                FilterId        = $filterId
                ActionType      = $actionType
                Flags           = $flags
                EffectiveWeight = $effectiveWeight
                Conditions      = $conditions
            }
        }
    }
    finally {
        if (Test-Path $tempFile) {
            Remove-Item $tempFile -Force -ErrorAction SilentlyContinue
        }
    }
}

# Enumerate all WFP filters using native P/Invoke
function Get-WfpFiltersNative {
    [CmdletBinding()]
    param()

    $engineHandle = [IntPtr]::Zero
    $enumHandle = [IntPtr]::Zero

    # WFP enumeration requires a 64-bit process on 64-bit Windows
    if ([System.Environment]::Is64BitOperatingSystem -and -not [System.Environment]::Is64BitProcess) {
        throw 'Get-CrwdHbfw requires a 64-bit PowerShell process. Launch powershell.exe from %SystemRoot%\System32\WindowsPowerShell\v1.0\ (not SysWOW64).'
    }

    try {
        # Try authn services in order; some environments restrict specific mechanisms.
        # 10 = RPC_C_AUTHN_WINNT, 9 = RPC_C_AUTHN_GSS_NEGOTIATE, MaxValue = RPC_C_AUTHN_DEFAULT, 0 = RPC_C_AUTHN_NONE
        $authnCandidates = [uint32[]]@(10, 9, [uint32]::MaxValue, 0)
        $hr = [uint32]1
        foreach ($authn in $authnCandidates) {
            $hr = [CrwdHbfw.WfpNative]::FwpmEngineOpen0($null, $authn, [IntPtr]::Zero, $null, [ref]$engineHandle)
            if ($hr -eq 0) { break }
            Write-Verbose "FwpmEngineOpen0(authnService=$authn) returned 0x$($hr.ToString('X8')) ($hr)"
            $engineHandle = [IntPtr]::Zero
        }
        if ($hr -ne 0) {
            if ($hr -eq 50) {
                # ERROR_NOT_SUPPORTED: the Fwpuclnt.dll RPC path is unavailable in this environment
                # (e.g. hypervisor/cloud VM restriction, AppLocker/WDAC policy, or Nano Server).
                # NOTE: netsh wfp XML parsing is the primary reliable mechanism until the P/Invoke
                # implementation is fully polished for all Windows environments. This is a normal
                # fallback, not an error condition.
                Write-Verbose "FwpmEngineOpen0 returned ERROR_NOT_SUPPORTED (0x00000032) on all auth types. Using netsh wfp XML parsing."
                return Get-WfpFiltersXml
            }
            $hexHr = '0x{0:X8}' -f $hr
            $hint = switch ($hr) {
                5 { ' Ensure you are running as Administrator.' }
                default { '' }
            }
            throw "FwpmEngineOpen0 failed with error $hexHr ($hr).$hint"
        }

        $hr = [CrwdHbfw.WfpNative]::FwpmFilterCreateEnumHandle0($engineHandle, [IntPtr]::Zero, [ref]$enumHandle)
        if ($hr -ne 0) {
            $hexHr = '0x{0:X8}' -f $hr
            throw "FwpmFilterCreateEnumHandle0 failed with error $hexHr ($hr)."
        }

        $batchSize = [uint32]4096
        $entries = [IntPtr]::Zero
        $numReturned = [uint32]0

        $condSize = [CrwdHbfw.WfpNative]::SizeOfCondition()

        do {
            $hr = [CrwdHbfw.WfpNative]::FwpmFilterEnum0($engineHandle, $enumHandle, $batchSize, [ref]$entries, [ref]$numReturned)
            if ($hr -ne 0) {
                $hexHr = '0x{0:X8}' -f $hr
                throw "FwpmFilterEnum0 failed with error $hexHr ($hr)."
            }

            if ($numReturned -gt 0 -and $entries -ne [IntPtr]::Zero) {
                for ($i = 0; $i -lt $numReturned; $i++) {
                    $filterPtr = [CrwdHbfw.WfpNative]::ReadPtrAt($entries, $i)
                    $filter = [CrwdHbfw.WfpNative]::MarshalFilter($filterPtr)

                    $filterName = $filter.displayData.name
                    $providerKeyStr = ''
                    if ($filter.providerKey -ne [IntPtr]::Zero) {
                        $pkGuid = [CrwdHbfw.WfpNative]::MarshalGuid($filter.providerKey)
                        $providerKeyStr = $pkGuid.ToString('B')
                    }
                    $actionType = [CrwdHbfw.WfpNative]::GetActionTypeName($filter.action.type)
                    $flags = [CrwdHbfw.WfpNative]::GetFlagsString($filter.flags)
                    $filterId = $filter.filterId
                    $effectiveWeight = [CrwdHbfw.WfpNative]::ReadValueAsString($filter.effectiveWeight)

                    $conditions = @()
                    if ($filter.numFilterConditions -gt 0 -and $filter.filterCondition -ne [IntPtr]::Zero) {
                        for ($j = 0; $j -lt $filter.numFilterConditions; $j++) {
                            $condPtr = [IntPtr]::Add($filter.filterCondition, $j * $condSize)
                            $cond = [CrwdHbfw.WfpNative]::MarshalCondition($condPtr)

                            $guidStr = $cond.fieldKey.ToString()
                            $fieldKeyName = if ($script:ConditionGuidMap.ContainsKey($guidStr)) {
                                $script:ConditionGuidMap[$guidStr]
                            }
                            else {
                                $guidStr
                            }
                            $matchType = $cond.matchType.ToString()
                            $rawValue = [CrwdHbfw.WfpNative]::ReadValueAsString($cond.conditionValue)
                            $value = Resolve-ConditionValue -FieldKeyName $fieldKeyName -RawValue $rawValue

                            $conditions += [PSCustomObject]@{
                                FieldKeyName = $fieldKeyName
                                MatchType    = $matchType
                                Value        = $value
                            }
                        }
                    }

                    [PSCustomObject]@{
                        Name            = $filterName
                        ProviderKey     = $providerKeyStr
                        FilterId        = $filterId
                        ActionType      = $actionType
                        Flags           = $flags
                        EffectiveWeight = $effectiveWeight
                        Conditions      = $conditions
                    }
                }
                # Free the batch
                [CrwdHbfw.WfpNative]::FwpmFreeMemory0([ref]$entries)
                $entries = [IntPtr]::Zero
            }
        } while ($numReturned -gt 0)

    }
    finally {
        if ($enumHandle -ne [IntPtr]::Zero) {
            [CrwdHbfw.WfpNative]::FwpmFilterDestroyEnumHandle0($engineHandle, $enumHandle) | Out-Null
        }
        if ($engineHandle -ne [IntPtr]::Zero) {
            [CrwdHbfw.WfpNative]::FwpmEngineClose0($engineHandle) | Out-Null
        }
    }
}

class CRWDFWFilter {
    # Optionally, add attributes to prevent invalid values
    [ValidateNotNullOrEmpty()][string]$Id
    [ValidateNotNullOrEmpty()][string]$ActionType
    [ValidateNotNullOrEmpty()][string]$EffectiveWeight
    [ValidateNotNullOrEmpty()][string]$RuleType
    $FWPM_CONDITION_ALE_APP_ID
    $FWPM_CONDITION_ALE_EFFECTIVE_NAME
    $FWPM_CONDITION_ALE_NAP_CONTEXT
    $FWPM_CONDITION_ALE_ORIGINAL_APP_ID
    $FWPM_CONDITION_ALE_PACKAGE_ID
    $FWPM_CONDITION_ALE_PROMISCUOUS_MODE
    $FWPM_CONDITION_ALE_REAUTH_REASON
    $FWPM_CONDITION_ALE_REMOTE_MACHINE_ID
    $FWPM_CONDITION_ALE_REMOTE_USER_ID
    $FWPM_CONDITION_ALE_SECURITY_ATTRIBUTE_FQBN_VALUE
    $FWPM_CONDITION_ALE_SIO_FIREWALL_SYSTEM_PORT
    $FWPM_CONDITION_ALE_USER_ID
    $FWPM_CONDITION_ARRIVAL_INTERFACE_INDEX
    $FWPM_CONDITION_ARRIVAL_INTERFACE_PROFILE_ID
    $FWPM_CONDITION_ARRIVAL_INTERFACE_TYPE
    $FWPM_CONDITION_ARRIVAL_TUNNEL_TYPE
    $FWPM_CONDITION_AUTHENTICATION_TYPE
    $FWPM_CONDITION_CLIENT_CERT_KEY_LENGTH
    $FWPM_CONDITION_CLIENT_CERT_OID
    $FWPM_CONDITION_CLIENT_TOKEN
    $FWPM_CONDITION_COMPARTMENT_ID
    $FWPM_CONDITION_CURRENT_PROFILE_ID
    $FWPM_CONDITION_DCOM_APP_ID
    $FWPM_CONDITION_DESTINATION_INTERFACE_INDEX
    $FWPM_CONDITION_DESTINATION_SUB_INTERFACE_INDEX
    $FWPM_CONDITION_DIRECTION
    $FWPM_CONDITION_EMBEDDED_LOCAL_ADDRESS_TYPE
    $FWPM_CONDITION_EMBEDDED_LOCAL_PORT
    $FWPM_CONDITION_EMBEDDED_PROTOCOL
    $FWPM_CONDITION_EMBEDDED_REMOTE_ADDRESS
    $FWPM_CONDITION_EMBEDDED_REMOTE_PORT
    $FWPM_CONDITION_ETHER_TYPE
    $FWPM_CONDITION_FLAGS
    $FWPM_CONDITION_IMAGE_NAME
    $FWPM_CONDITION_INTERFACE_INDEX
    $FWPM_CONDITION_INTERFACE_MAC_ADDRESS
    $FWPM_CONDITION_INTERFACE_QUARANTINE_EPOCH
    $FWPM_CONDITION_INTERFACE_TYPE
    $FWPM_CONDITION_IPSEC_POLICY_KEY
    $FWPM_CONDITION_IPSEC_SECURITY_REALM_ID
    $FWPM_CONDITION_IP_ARRIVAL_INTERFACE
    $FWPM_CONDITION_IP_DESTINATION_ADDRESS
    $FWPM_CONDITION_IP_DESTINATION_ADDRESS_TYPE
    $FWPM_CONDITION_IP_DESTINATION_PORT
    $FWPM_CONDITION_IP_FORWARD_INTERFACE
    $FWPM_CONDITION_IP_LOCAL_ADDRESS
    $FWPM_CONDITION_IP_LOCAL_ADDRESS_TYPE
    $FWPM_CONDITION_IP_LOCAL_ADDRESS_V4
    $FWPM_CONDITION_IP_LOCAL_ADDRESS_V6
    $FWPM_CONDITION_IP_LOCAL_INTERFACE
    $FWPM_CONDITION_IP_LOCAL_PORT
    $FWPM_CONDITION_IP_NEXTHOP_ADDRESS
    $FWPM_CONDITION_IP_NEXTHOP_INTERFACE
    $FWPM_CONDITION_IP_PHYSICAL_ARRIVAL_INTERFACE
    $FWPM_CONDITION_IP_PHYSICAL_NEXTHOP_INTERFACE
    $FWPM_CONDITION_IP_PROTOCOL
    $FWPM_CONDITION_IP_REMOTE_ADDRESS
    $FWPM_CONDITION_IP_REMOTE_ADDRESS_V4
    $FWPM_CONDITION_IP_REMOTE_ADDRESS_V6
    $FWPM_CONDITION_IP_REMOTE_PORT
    $FWPM_CONDITION_IP_SOURCE_ADDRESS
    $FWPM_CONDITION_IP_SOURCE_PORT
    $FWPM_CONDITION_KM_AUTH_NAP_CONTEXT
    $FWPM_CONDITION_KM_MODE
    $FWPM_CONDITION_KM_TYPE
    $FWPM_CONDITION_L2_FLAGS
    $FWPM_CONDITION_LOCAL_INTERFACE_PROFILE_ID
    $FWPM_CONDITION_MAC_DESTINATION_ADDRESS
    $FWPM_CONDITION_MAC_DESTINATION_ADDRESS_TYPE
    $FWPM_CONDITION_MAC_LOCAL_ADDRESS
    $FWPM_CONDITION_MAC_LOCAL_ADDRESS_TYPE
    $FWPM_CONDITION_MAC_REMOTE_ADDRESS
    $FWPM_CONDITION_MAC_REMOTE_ADDRESS_TYPE
    $FWPM_CONDITION_MAC_SOURCE_ADDRESS
    $FWPM_CONDITION_MAC_SOURCE_ADDRESS_TYPE
    $FWPM_CONDITION_NDIS_MEDIA_TYPE
    $FWPM_CONDITION_NDIS_PHYSICAL_MEDIA_TYPE
    $FWPM_CONDITION_NDIS_PORT
    $FWPM_CONDITION_NET_EVENT_TYPE
    $FWPM_CONDITION_NEXTHOP_INTERFACE_INDEX
    $FWPM_CONDITION_NEXTHOP_INTERFACE_PROFILE_ID
    $FWPM_CONDITION_NEXTHOP_INTERFACE_TYPE
    $FWPM_CONDITION_NEXTHOP_SUB_INTERFACE_INDEX
    $FWPM_CONDITION_NEXTHOP_TUNNEL_TYPE
    $FWPM_CONDITION_ORIGINAL_ICMP_TYPE
    $FWPM_CONDITION_ORIGINAL_PROFILE_ID
    $FWPM_CONDITION_PEER_NAME
    $FWPM_CONDITION_PIPE
    $FWPM_CONDITION_PROCESS_WITH_RPC_IF_UUID
    $FWPM_CONDITION_QM_MODE
    $FWPM_CONDITION_REAUTHORIZE_REASON
    $FWPM_CONDITION_REMOTE_ID
    $FWPM_CONDITION_REMOTE_USER_TOKEN
    $FWPM_CONDITION_RESERVED0
    $FWPM_CONDITION_RESERVED1
    $FWPM_CONDITION_RESERVED10
    $FWPM_CONDITION_RESERVED11
    $FWPM_CONDITION_RESERVED12
    $FWPM_CONDITION_RESERVED13
    $FWPM_CONDITION_RESERVED14
    $FWPM_CONDITION_RESERVED15
    $FWPM_CONDITION_RESERVED2
    $FWPM_CONDITION_RESERVED3
    $FWPM_CONDITION_RESERVED4
    $FWPM_CONDITION_RESERVED5
    $FWPM_CONDITION_RESERVED6
    $FWPM_CONDITION_RESERVED7
    $FWPM_CONDITION_RESERVED8
    $FWPM_CONDITION_RESERVED9
    $FWPM_CONDITION_RPC_AUTH_LEVEL
    $FWPM_CONDITION_RPC_AUTH_TYPE
    $FWPM_CONDITION_RPC_EP_FLAGS
    $FWPM_CONDITION_RPC_EP_VALUE
    $FWPM_CONDITION_RPC_IF_FLAG
    $FWPM_CONDITION_RPC_IF_UUID
    $FWPM_CONDITION_RPC_IF_VERSION
    $FWPM_CONDITION_RPC_PROTOCOL
    $FWPM_CONDITION_RPC_PROXY_AUTH_TYPE
    $FWPM_CONDITION_RPC_SERVER_NAME
    $FWPM_CONDITION_RPC_SERVER_PORT
    $FWPM_CONDITION_SEC_ENCRYPT_ALGORITHM
    $FWPM_CONDITION_SEC_KEY_SIZE
    $FWPM_CONDITION_SOURCE_INTERFACE_INDEX
    $FWPM_CONDITION_SOURCE_SUB_INTERFACE_INDEX
    $FWPM_CONDITION_SUB_INTERFACE_INDEX
    $FWPM_CONDITION_TUNNEL_TYPE
    $FWPM_CONDITION_VLAN_ID
    $FWPM_CONDITION_VSWITCH_DESTINATION_INTERFACE_ID
    $FWPM_CONDITION_VSWITCH_DESTINATION_INTERFACE_TYPE
    $FWPM_CONDITION_VSWITCH_DESTINATION_VM_ID
    $FWPM_CONDITION_VSWITCH_ID
    $FWPM_CONDITION_VSWITCH_NETWORK_TYPE
    $FWPM_CONDITION_VSWITCH_SOURCE_INTERFACE_ID
    $FWPM_CONDITION_VSWITCH_SOURCE_INTERFACE_TYPE
    $FWPM_CONDITION_VSWITCH_SOURCE_VM_ID
    $FWPM_CONDITION_VSWITCH_TENANT_NETWORK_ID
    $FWPM_CONNECTION_ENUM_FLAG_QUERY_BYTES_TRANSFERRED
    $FWPM_CONNECTION_EVENT_ADD
    $FWPM_CONNECTION_EVENT_DELETE
    $FWPM_CONNECTION_EVENT_MAX
}

function Test-isIPv4([System.Net.IPAddress]$addr) {
    return ($addr.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork)
}    

function Test-isIPv6([System.Net.IPAddress]$addr) {
    return ($addr.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetworkV6)
}


function Get-StagedWFPFilter {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [string]$ActionType = '',
        [string]$Id = '',
        [string]$RuleType = '[default]',
        [switch]$IncludeAppId
    )

    #If Id is not null then set RuleType to empty string if RuleType is default
    if ($Id) {
        if ($RuleType -eq '[default]') {
            $RuleType = ''
        }
    }

    # If RuleType is default then set RuleType to 'Persistent, Indexed'
    if ($RuleType -eq '[default]') {
        $RuleType = 'Persistent, Indexed'
    }

    Write-Debug "Get-StagedWFPFilter: ActionType='$ActionType' Id='$Id' RuleType='$RuleType'"

    # Validate ActionType: ActionType must be either 'Permit' or 'Block'
    $ActionTypeC = $ActionType.ToUpper()
    if (($ActionTypeC -ne '') -and ($ActionTypeC -ne 'PERMIT') -and ($ActionTypeC -ne 'BLOCK')) {
        Write-Error "Invalid ActionType: '$ActionType'. ActionType must be 'Permit' or 'Block'."
        return
    }

    # Validate RuleType: RuleType must be either 'Persistent, Indexed' or 'BootTime, Indexed'
    $RuleTypeC = $RuleType.ToUpper()
    if (($RuleTypeC -ne '') -and ($RuleTypeC -ne 'PERSISTENT, INDEXED') -and ($RuleTypeC -ne 'BOOTTIME, INDEXED')) {
        Write-Error "Invalid RuleType: '$RuleType'. RuleType must be 'Persistent, Indexed' or 'BootTime, Indexed'."
        return
    }

    Write-Debug "Get-StagedWFPFilter: Enumerating WFP filters via native API"

    $FF = @()
    foreach ($f in (Get-WfpFiltersNative)) {
        # Filter by CrowdStrike WFP Filter name
        if ($f.Name -ne 'CrowdStrike WFP Filter') { continue }

        # Secondary guard: skip if a ProviderKey is present but does not match CrowdStrike's
        $CrwdProviderKey = '{dd00a9d2-2593-497a-b84e-a1c47ab952d5}'
        if ($f.ProviderKey -and ($f.ProviderKey -ne $CrwdProviderKey)) { continue }

        # Filter by ActionType
        if ($ActionType -and ($f.ActionType -ne $ActionType)) { continue }

        # Filter by FilterId
        if ($Id -and ($f.FilterId -ne $Id)) { continue }

        # Filter by Flags (RuleType)
        if ($RuleType -and ($f.Flags -ne $RuleType)) { continue }

        $E = [CRWDFWFilter]::new()
        $E.Id = "$($f.FilterId)"
        $E.ActionType = "$($f.ActionType)"
        $E.EffectiveWeight = "$($f.EffectiveWeight)"
        $E.RuleType = "$($f.Flags)"
        foreach ($c in $f.Conditions) {
            $propName = $c.FieldKeyName
            # Only set properties that exist on CRWDFWFilter
            if ($E.PSObject.Properties.Name -contains $propName) {
                if ($c.MatchType -eq 'Equal') {
                    $conditionText = [string]$c.Value
                }
                else {
                    $conditionText = [string]$c.MatchType + ':' + [string]$c.Value
                }
                if ($null -eq $E.$propName) {
                    $E.$propName = $conditionText
                }
                else {
                    $E.$propName = @($E.$propName) + $conditionText
                }
            }
        }

        # By default exclude filters that carry an ALE_APP_ID condition (app-specific rules).
        # Use -IncludeAppId to include them.
        if (-not $IncludeAppId -and $E.FWPM_CONDITION_ALE_APP_ID) { continue }

        $FF += $E
    }
    return $FF
}

function Get-CrwdHbfw {
    <#
    .SYNOPSIS
    Enumerate CrowdStrike Host-Based Firewall (WFP) filters with optional filtering.

    .DESCRIPTION
    Get-CrwdHbfw queries the Windows Filtering Platform (WFP) engine via
    FwpmFilterEnum0 and returns filters created by the CrowdStrike Falcon sensor.

    Filters are returned as CRWDFWFilter objects. Results can be narrowed by
    action type, rule type, filter ID, local/remote port, local/remote IP address,
    IP protocol, or application path.

    By default (RuleType '[default]') the function returns Persistent+Indexed
    filters, which represent the active CrowdStrike policy rules. Use
    -RuleType 'BootTime, Indexed' to enumerate boot-time filters instead.

    Requires Windows 10/11 or Windows Server 2016+, an elevated (Administrator)
    session, the Base Filtering Engine (BFE) service running, and the CrowdStrike
    Falcon sensor installed.

    .PARAMETER ActionType
    Filters results to only Permit or Block rules. Accepts '', 'Permit', or 'Block'.
    Defaults to '' (all action types).

    .PARAMETER Id
    Filters to the specific WFP filter ID (FilterId). Accepts a numeric string.

    .PARAMETER RuleType
    Filters by rule persistence type. Valid values:
      ''                    - no filter (all types)
      '[default]'           - Persistent, Indexed (active policy rules; this is the default)
      'Persistent, Indexed' - explicitly select persistent indexed filters
      'BootTime, Indexed'   - boot-time filters applied before BFE starts

    .PARAMETER LPort
    Filters by local port number (1-65535).

    .PARAMETER RPort
    Filters by remote port number (1-65535).

    .PARAMETER LIP
    Filters by local IP address or CIDR range (e.g. 192.168.1.1 or 10.0.0.0/8).

    .PARAMETER RIP
    Filters by remote IP address or CIDR range (e.g. 10.0.0.0/8).

    .PARAMETER Protocol
    Filters by IP protocol name or number (e.g. TCP, UDP, 6, 17).

    .PARAMETER AppId
    Filters by application path (FWPM_CONDITION_ALE_APP_ID). Partial or full
    device path accepted (e.g. \device\harddiskvolume3\windows\system32\svchost.exe).
    Implies -IncludeAppId automatically.

    .PARAMETER IncludeAppId
    When specified, includes filters that carry an ALE_APP_ID condition (app-specific
    rules for System, svchost.exe, lsass.exe, etc.). By default these are hidden so
    that results show only protocol/port-based policy rules.

    .INPUTS
    None. Get-CrwdHbfw does not accept pipeline input.

    .OUTPUTS
    CRWDFWFilter
    Each object contains: Id, ActionType, EffectiveWeight, RuleType, and any
    FWPM_CONDITION_* properties present on the filter (e.g.
    FWPM_CONDITION_IP_LOCAL_PORT, FWPM_CONDITION_IP_REMOTE_ADDRESS,
    FWPM_CONDITION_ALE_APP_ID, etc.).

    .NOTES
    Requirements:
      - Windows 10 / 11 or Windows Server 2016+
      - PowerShell running as Administrator
      - Base Filtering Engine (BFE) service must be running
      - CrowdStrike Falcon sensor must be installed

    .EXAMPLE
    PS> Get-CrwdHbfw

    Returns all CrowdStrike WFP filters (Persistent, Indexed by default).

    .EXAMPLE
    PS> Get-CrwdHbfw -ActionType Permit -LPort 3389

    Returns Permit rules that match local port 3389 (RDP).

    .EXAMPLE
    PS> Get-CrwdHbfw -ActionType Block -LPort 50000

    Returns Block rules on local port 50000.

    .EXAMPLE
    PS> Get-CrwdHbfw -ActionType Block -RPort 22 -RIP 10.0.0.0/8

    Returns Block rules targeting remote port 22 within the 10.0.0.0/8 subnet.

    .EXAMPLE
    PS> Get-CrwdHbfw -RuleType 'BootTime, Indexed'

    Returns boot-time WFP filters created by the Falcon sensor.

    .EXAMPLE
    PS> Get-CrwdHbfw -Protocol TCP -ActionType Block | Format-CrwdHbfw

    Returns all blocked TCP filters and formats the output as a table.

    .EXAMPLE
    PS> Get-CrwdHbfw -Id 123456

    Returns the specific WFP filter with FilterId 123456.

    .LINK
    Format-CrwdHbfw

#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [ValidateSet('', 'Permit', 'Block')]
        [string]$ActionType = '',
        [ValidatePattern('^(\d+|)$')]
        [string]$Id = '',
        [ValidateSet('', '[default]', 'Persistent, Indexed', 'BootTime, Indexed')]
        [string]$RuleType = '[default]',
        [ValidatePattern('^(\d{1,5}|)$')]
        [string]$LPort = '',
        [ValidatePattern('^(\d{1,5}|)$')]
        [string]$RPort = '',
        [ValidateScript({ $_ -eq '' -or ($null -ne (($_ -split '/')[0] -as [System.Net.IPAddress])) })]
        [string]$LIP = '',
        [ValidateScript({ $_ -eq '' -or ($null -ne (($_ -split '/')[0] -as [System.Net.IPAddress])) })]
        [string]$RIP = '',
        [ValidatePattern('^[a-zA-Z0-9]*$')]
        [string]$Protocol = '',
        [ValidatePattern("^[^']*$")]
        [string]$AppId = '',
        [switch]$IncludeAppId
    )

    $ParamHash = [ordered]@{
        ActionType = $ActionType;
        Id         = $Id;
        RuleType   = $RuleType
    }
    Write-Debug "Get-CrwdHbfw ParamHash: $($ParamHash | ConvertTo-Json -Compress)"

    # Build secondary filter string for post-filtering on condition properties
    
    $N2Fstring = ''
    
    if ($LPort) {
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_IP_LOCAL_PORT -EQ ' + "'" + $LPort + "')"
    }

    if ($RPort) {
        if ($N2Fstring -NE '') { $N2Fstring = $N2Fstring + ' -AND' }
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_IP_REMOTE_PORT -EQ ' + "'" + $RPort + "')"
    }

    if ($LIP) {
        if ($N2Fstring -NE '') { $N2Fstring = $N2Fstring + ' -AND' }
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_IP_LOCAL_ADDRESS -EQ ' + "'" + $LIP + "')"
    }

    if ($RIP) {
        if ($N2Fstring -NE '') { $N2Fstring = $N2Fstring + ' -AND' }
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_IP_REMOTE_ADDRESS -EQ ' + "'" + $RIP + "')"
    }

    if ($Protocol) {
        if ($N2Fstring -NE '') { $N2Fstring = $N2Fstring + ' -AND' }
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_IP_PROTOCOL -EQ ' + "'" + $Protocol + "')"
    }

    if ($AppId) {
        if ($N2Fstring -NE '') { $N2Fstring = $N2Fstring + ' -AND' }
        $N2Fstring = $N2Fstring + ' ($_.FWPM_CONDITION_ALE_APP_ID -EQ ' + "'" + $AppId + "')"
    }

    Write-Debug "Get-CrwdHbfw N2Fstring: $N2Fstring"

    if ($PSBoundParameters.ContainsKey('Debug')) { $ParamHash['Debug'] = $true }

    # Auto-enable IncludeAppId when -AppId is used (caller explicitly wants ALE filters)
    if ($IncludeAppId -or $AppId) { $ParamHash['IncludeAppId'] = $true }

    if ($N2Fstring -EQ '') {
        Get-StagedWFPFilter @ParamHash
    }
    else {
        $N2fsb = [scriptblock]::Create($N2Fstring)
        Get-StagedWFPFilter @ParamHash | Where-Object -FilterScript $N2fsb
    }

}

function Format-CrwdHbfw {
    <#
    .SYNOPSIS
    Format a CRWDFWFilter object as a human-readable property list.

    .DESCRIPTION
    Format-CrwdHbfw prints each non-null property of a CRWDFWFilter object on its
    own line. The filter ID is displayed in both decimal and hexadecimal. Properties
    with null or empty values are suppressed.

    Accepts pipeline input from Get-CrwdHbfw.

    .PARAMETER Filter
    One or more CRWDFWFilter objects to format. Accepts pipeline input.

    .INPUTS
    CRWDFWFilter. Pipe the output of Get-CrwdHbfw directly to Format-CrwdHbfw.

    .OUTPUTS
    System.String. One line per non-null property, followed by a blank line between filters.

    .EXAMPLE
    PS> Get-CrwdHbfw | Format-CrwdHbfw

    Formats all CrowdStrike WFP filters as a property list.

    .EXAMPLE
    PS> Get-CrwdHbfw -ActionType Block -LPort 3389 | Format-CrwdHbfw

    Formats all Block rules on local port 3389.

    .EXAMPLE
    PS> $filter = Get-CrwdHbfw -Id 123456
    PS> Format-CrwdHbfw -Filter $filter

    Formats a single filter retrieved by ID.

    .LINK
    Get-CrwdHbfw

    #>
    param(
        [Parameter(Mandatory = $True, ValuefromPipeline = $True)]
        [CRWDFWFilter[]]$Filter
    )
    if ($input.Count -gt 1) {
        # ForEach i in $input { Format-CrwdHbfw $i }
        $input | ForEach-Object { Format-CrwdHbfw $_ }
        
    } 
    else {
        # Print the object and all its properties if the property is not null
    

        $Filter | Get-Member -MemberType Property | Sort-Object -Property Definition | ForEach-Object { 
            if ($Filter.$($_.Name)) {
                if ($_.Name -eq 'Id') {
                    # convert Id of type int to hex string
                    Write-Output "Id: $($Filter.Id) [HEX: 0x$(([int32]$Filter.Id).ToString('X'))]"
                }
                else {
                    Write-Output "$($_.Name): $($Filter.$($_.Name))" 
                }
            
            } 
        }
        Write-Output ""
    }
}
