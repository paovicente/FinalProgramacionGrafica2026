// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_WeaponEnergy"
{
	Properties
	{
		_OcclusionMap("OcclusionMap", 2D) = "white" {}
		_MainTexture("MainTexture", 2D) = "white" {}
		_MetallicMap("MetallicMap", 2D) = "white" {}
		_NormalMap("NormalMap", 2D) = "bump" {}
		_EmissionMap("EmissionMap", 2D) = "white" {}
		_PulseSpeed("PulseSpeed", Float) = 3
		_MinEmission("MinEmission", Float) = 0
		_MaxEmission("MaxEmission", Float) = 3
		_ShotIntensity("ShotIntensity", Range( 0 , 10)) = 0
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Opaque"  "Queue" = "Geometry+0" "IsEmissive" = "true"  }
		Cull Back
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 3.0
		#pragma surface surf Standard keepalpha addshadow fullforwardshadows 
		struct Input
		{
			float2 uv_texcoord;
		};

		uniform sampler2D _NormalMap;
		uniform float4 _NormalMap_ST;
		uniform sampler2D _MainTexture;
		uniform float4 _MainTexture_ST;
		uniform sampler2D _EmissionMap;
		uniform float4 _EmissionMap_ST;
		uniform float _PulseSpeed;
		uniform float _MinEmission;
		uniform float _MaxEmission;
		uniform float _ShotIntensity;
		uniform sampler2D _MetallicMap;
		uniform float4 _MetallicMap_ST;
		uniform sampler2D _OcclusionMap;
		uniform float4 _OcclusionMap_ST;

		void surf( Input i , inout SurfaceOutputStandard o )
		{
			float2 uv_NormalMap = i.uv_texcoord * _NormalMap_ST.xy + _NormalMap_ST.zw;
			o.Normal = UnpackNormal( tex2D( _NormalMap, uv_NormalMap ) );
			float2 uv_MainTexture = i.uv_texcoord * _MainTexture_ST.xy + _MainTexture_ST.zw;
			float4 color10 = IsGammaSpace() ? float4(0.7921569,0.7921569,0.7921569,0) : float4(0.5906189,0.5906189,0.5906189,0);
			o.Albedo = ( tex2D( _MainTexture, uv_MainTexture ) * color10 ).rgb;
			float2 uv_EmissionMap = i.uv_texcoord * _EmissionMap_ST.xy + _EmissionMap_ST.zw;
			o.Emission = ( ( tex2D( _EmissionMap, uv_EmissionMap ) * (_MinEmission + (sin( ( _Time.y * _PulseSpeed ) ) - -1.0) * (_MaxEmission - _MinEmission) / (1.0 - -1.0)) ) * _ShotIntensity ).rgb;
			float2 uv_MetallicMap = i.uv_texcoord * _MetallicMap_ST.xy + _MetallicMap_ST.zw;
			float4 tex2DNode3 = tex2D( _MetallicMap, uv_MetallicMap );
			o.Metallic = tex2DNode3.r;
			o.Smoothness = tex2DNode3.a;
			float2 uv_OcclusionMap = i.uv_texcoord * _OcclusionMap_ST.xy + _OcclusionMap_ST.zw;
			o.Occlusion = tex2D( _OcclusionMap, uv_OcclusionMap ).g;
			o.Alpha = 1;
		}

		ENDCG
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18900
442;73;975;473;2165.996;299.737;1.937999;False;False
Node;AmplifyShaderEditor.CommentaryNode;21;-1773.909,-33.60642;Inherit;False;559.1244;241.2229;Generación del pulso;3;13;19;12;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleTimeNode;12;-1732.442,16.39357;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;13;-1742.243,108.0182;Inherit;False;Property;_PulseSpeed;PulseSpeed;5;0;Create;True;0;0;0;False;0;False;3;10;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;19;-1532.565,22.66129;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;22;-1006.846,-122.8594;Inherit;False;727.9677;364.868;control de emisión;6;14;16;17;18;37;36;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;18;-982.4891,160.5633;Inherit;False;Property;_MaxEmission;MaxEmission;7;0;Create;True;0;0;0;False;0;False;3;8;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;17;-978.3084,81.65879;Inherit;False;Property;_MinEmission;MinEmission;6;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;6;-1476.49,-245.9294;Inherit;True;Property;_EmissionMap;EmissionMap;4;0;Create;True;0;0;0;False;0;False;-1;70b0f4477819b444d8ec728d9a747f2d;70b0f4477819b444d8ec728d9a747f2d;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SinOpNode;15;-1178,32.68135;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.WireNode;20;-1107.623,-106.2032;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.TFHCRemapNode;16;-718.1161,-7.595806;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;-1;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;36;-641.4932,160.5868;Inherit;False;Property;_ShotIntensity;ShotIntensity;9;0;Create;True;0;0;0;False;0;False;0;1;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;10;-685.7018,-536.6033;Inherit;False;Constant;_Color0;Color 0;5;0;Create;True;0;0;0;False;0;False;0.7921569,0.7921569,0.7921569,0;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;14;-534.985,-83.39295;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;2;-724.316,-730.7634;Inherit;True;Property;_MainTexture;MainTexture;1;0;Create;True;0;0;0;False;0;False;-1;e603385ca167c2343903f245e8a4902a;e603385ca167c2343903f245e8a4902a;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;37;-397.8683,-86.65173;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;3;-620.0519,289.9511;Inherit;True;Property;_MetallicMap;MetallicMap;2;0;Create;True;0;0;0;False;0;False;-1;d74d32127c050854ca238e06e9a97897;d74d32127c050854ca238e06e9a97897;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;11;-320.0986,-563.8871;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;1;-613.3472,517.1384;Inherit;True;Property;_OcclusionMap;OcclusionMap;0;0;Create;True;0;0;0;False;0;False;-1;5105f00c7344a1f4da73431645e12c6f;5105f00c7344a1f4da73431645e12c6f;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;4;-703.8668,-340.1415;Inherit;True;Property;_NormalMap;NormalMap;3;0;Create;True;0;0;0;False;0;False;-1;2c5e752668bcc5740a7ded74f3bde6cd;2c5e752668bcc5740a7ded74f3bde6cd;True;0;True;bump;Auto;True;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;27;-1363.463,457.7932;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;25;-1773.485,521.5452;Inherit;False;Property;_WaveFrequency;WaveFrequency;8;0;Create;True;0;0;0;False;0;False;0;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;35;-1856.619,431.5077;Inherit;False;False;True;False;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;26;-1537.301,447.9734;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.PosVertexDataNode;34;-2050.138,410.9419;Inherit;False;0;0;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;20.28127,-443.2914;Float;False;True;-1;2;ASEMaterialInspector;0;0;Standard;SH_WeaponEnergy;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;0;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Opaque;0.5;True;True;0;False;Opaque;;Geometry;All;14;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;True;0;0;False;-1;0;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;-1;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;19;0;12;0
WireConnection;19;1;13;0
WireConnection;15;0;19;0
WireConnection;20;0;6;0
WireConnection;16;0;15;0
WireConnection;16;3;17;0
WireConnection;16;4;18;0
WireConnection;14;0;20;0
WireConnection;14;1;16;0
WireConnection;37;0;14;0
WireConnection;37;1;36;0
WireConnection;11;0;2;0
WireConnection;11;1;10;0
WireConnection;27;1;26;0
WireConnection;35;0;34;2
WireConnection;26;0;35;0
WireConnection;26;1;25;0
WireConnection;0;0;11;0
WireConnection;0;1;4;0
WireConnection;0;2;37;0
WireConnection;0;3;3;1
WireConnection;0;4;3;4
WireConnection;0;5;1;2
ASEEND*/
//CHKSM=5F39E2248384B3DED02A3DAADC2E3F7C80DF1973