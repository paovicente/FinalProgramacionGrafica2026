// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_PortalStone"
{
	Properties
	{
		_StoneColor("StoneColor", Color) = (0.3333333,0.3686275,0.4,0)
		_StoneMetallic("StoneMetallic", Float) = 0
		_StoneSmoothness("StoneSmoothness", Float) = 0.15
		_EnergyCenter("EnergyCenter", Vector) = (0,0,0,0)
		_EnergyIntensity("EnergyIntensity", Float) = 0
		_PortalHalfSize("PortalHalfSize", Vector) = (0,0,0,0)
		_ContactWidth("ContactWidth", Float) = 0
		_FresnelPower("FresnelPower", Float) = 0
		_PulseSpeed("PulseSpeed", Float) = 2
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Opaque"  "Queue" = "Geometry+0" "IsEmissive" = "true"  }
		Cull Back
		ZWrite On
		CGINCLUDE
		#include "UnityShaderVariables.cginc"
		#include "UnityPBSLighting.cginc"
		#include "Lighting.cginc"
		#pragma target 3.0
		struct Input
		{
			float3 worldPos;
			float3 worldNormal;
		};

		uniform float4 _StoneColor;
		uniform float _EnergyIntensity;
		uniform float _ContactWidth;
		uniform float3 _EnergyCenter;
		uniform float3 _PortalHalfSize;
		uniform float _FresnelPower;
		uniform float _PulseSpeed;
		uniform float _StoneMetallic;
		uniform float _StoneSmoothness;

		void surf( Input i , inout SurfaceOutputStandard o )
		{
			o.Albedo = _StoneColor.rgb;
			float4 color9 = IsGammaSpace() ? float4(0.1960784,0.7843137,0.8588235,0) : float4(0.03189603,0.5775805,0.7083759,0);
			float3 ase_worldPos = i.worldPos;
			float smoothstepResult16 = smoothstep( 0.0 , _ContactWidth , length( max( ( abs( ( ase_worldPos - _EnergyCenter ) ) - _PortalHalfSize ) , float3( 0,0,0 ) ) ));
			float ContactMask27 = ( 1.0 - smoothstepResult16 );
			float3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			float3 ase_worldNormal = i.worldNormal;
			float fresnelNdotV29 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode29 = ( 0.0 + 1.0 * pow( 1.0 - fresnelNdotV29, _FresnelPower ) );
			float lerpResult31 = lerp( 0.15 , 1.0 , fresnelNode29);
			float StoneEnergyMask34 = ( ContactMask27 * lerpResult31 );
			o.Emission = ( color9 * _EnergyIntensity * StoneEnergyMask34 * (0.5 + (sin( ( _Time.y * _PulseSpeed ) ) - -1.0) * (1.0 - 0.5) / (1.0 - -1.0)) ).rgb;
			o.Metallic = _StoneMetallic;
			o.Smoothness = _StoneSmoothness;
			o.Alpha = 1;
		}

		ENDCG
		CGPROGRAM
		#pragma surface surf Standard keepalpha fullforwardshadows 

		ENDCG
		Pass
		{
			Name "ShadowCaster"
			Tags{ "LightMode" = "ShadowCaster" }
			ZWrite On
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0
			#pragma multi_compile_shadowcaster
			#pragma multi_compile UNITY_PASS_SHADOWCASTER
			#pragma skip_variants FOG_LINEAR FOG_EXP FOG_EXP2
			#include "HLSLSupport.cginc"
			#if ( SHADER_API_D3D11 || SHADER_API_GLCORE || SHADER_API_GLES || SHADER_API_GLES3 || SHADER_API_METAL || SHADER_API_VULKAN )
				#define CAN_SKIP_VPOS
			#endif
			#include "UnityCG.cginc"
			#include "Lighting.cginc"
			#include "UnityPBSLighting.cginc"
			struct v2f
			{
				V2F_SHADOW_CASTER;
				float3 worldPos : TEXCOORD1;
				float3 worldNormal : TEXCOORD2;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};
			v2f vert( appdata_full v )
			{
				v2f o;
				UNITY_SETUP_INSTANCE_ID( v );
				UNITY_INITIALIZE_OUTPUT( v2f, o );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );
				UNITY_TRANSFER_INSTANCE_ID( v, o );
				float3 worldPos = mul( unity_ObjectToWorld, v.vertex ).xyz;
				half3 worldNormal = UnityObjectToWorldNormal( v.normal );
				o.worldNormal = worldNormal;
				o.worldPos = worldPos;
				TRANSFER_SHADOW_CASTER_NORMALOFFSET( o )
				return o;
			}
			half4 frag( v2f IN
			#if !defined( CAN_SKIP_VPOS )
			, UNITY_VPOS_TYPE vpos : VPOS
			#endif
			) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( IN );
				Input surfIN;
				UNITY_INITIALIZE_OUTPUT( Input, surfIN );
				float3 worldPos = IN.worldPos;
				half3 worldViewDir = normalize( UnityWorldSpaceViewDir( worldPos ) );
				surfIN.worldPos = worldPos;
				surfIN.worldNormal = IN.worldNormal;
				SurfaceOutputStandard o;
				UNITY_INITIALIZE_OUTPUT( SurfaceOutputStandard, o )
				surf( surfIN, o );
				#if defined( CAN_SKIP_VPOS )
				float2 vpos = IN.pos;
				#endif
				SHADOW_CASTER_FRAGMENT( IN )
			}
			ENDCG
		}
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18900
242;72;1671;939;2914.323;680.5009;1.847562;False;False
Node;AmplifyShaderEditor.CommentaryNode;42;-2637.651,-247.4166;Inherit;False;1650.668;429.4247;mascara de contacto;12;10;4;12;24;22;25;26;23;14;16;18;27;;1,1,1,1;0;0
Node;AmplifyShaderEditor.WorldPosInputsNode;10;-2584.031,-197.4166;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.Vector3Node;4;-2587.651,-31.48402;Inherit;False;Property;_EnergyCenter;EnergyCenter;3;0;Create;True;0;0;0;False;0;False;0,0,0;-0.3911351,2.41,-4.0366;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleSubtractOpNode;12;-2326.405,-132.9976;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.Vector3Node;22;-2227.281,-21.71849;Inherit;False;Property;_PortalHalfSize;PortalHalfSize;5;0;Create;True;0;0;0;False;0;False;0,0,0;1.25,1.75,0.01;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.AbsOpNode;24;-2151.427,-105.8136;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;25;-2005.829,-61.01364;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMaxOpNode;26;-1828.482,-59.6586;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.LengthOpNode;14;-1667.184,-49.00547;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;23;-1737.421,66.00816;Inherit;False;Property;_ContactWidth;ContactWidth;6;0;Create;True;0;0;0;False;0;False;0;0.2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;16;-1533.181,-37.99577;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;43;-2517.1,211.2271;Inherit;False;1158.822;467.9972;fresnel;6;30;29;31;32;34;33;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;30;-2467.1,563.2244;Inherit;False;Property;_FresnelPower;FresnelPower;7;0;Create;True;0;0;0;False;0;False;0;3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;18;-1368.771,-15.48273;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.FresnelNode;29;-2240.331,471.9665;Inherit;False;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;5;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;27;-1210.983,-16.36001;Inherit;False;ContactMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;41;-1148.578,264.0972;Inherit;False;732.5429;258.562;energy pulse;5;36;39;38;37;35;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;33;-1990.805,261.2271;Inherit;False;27;ContactMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;31;-1987.676,371.6331;Inherit;False;3;0;FLOAT;0.15;False;1;FLOAT;1;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;35;-1079.503,388.7778;Inherit;False;Property;_PulseSpeed;PulseSpeed;8;0;Create;True;0;0;0;False;0;False;2;2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;36;-1108.709,312.1379;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;32;-1782.313,364.336;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;37;-901.2996,327.4328;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;38;-757.2997,336.4327;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;34;-1600.278,399.0415;Inherit;False;StoneEnergyMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCRemapNode;39;-607.2999,339.4327;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;-1;False;2;FLOAT;1;False;3;FLOAT;0.5;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;8;-615.9634,79.29521;Inherit;False;Property;_EnergyIntensity;EnergyIntensity;4;0;Create;True;0;0;0;False;0;False;0;0.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;40;-646.3346,172.1021;Inherit;False;34;StoneEnergyMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;9;-620.0347,-107.2044;Inherit;False;Constant;_EnergyColor;EnergyColor;3;1;[HDR];Create;True;0;0;0;False;0;False;0.1960784,0.7843137,0.8588235,0;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;20;-285.2739,-5.833492;Inherit;False;4;4;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;2;-300.902,138.1012;Inherit;False;Property;_StoneMetallic;StoneMetallic;1;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;3;-307.8416,227.4282;Inherit;False;Property;_StoneSmoothness;StoneSmoothness;2;0;Create;True;0;0;0;False;0;False;0.15;0.15;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;1;-486.4841,-287.1946;Inherit;False;Property;_StoneColor;StoneColor;0;0;Create;True;0;0;0;False;0;False;0.3333333,0.3686275,0.4,0;0.3333333,0.3686274,0.3999999,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;0,0;Float;False;True;-1;2;ASEMaterialInspector;0;0;Standard;SH_PortalStone;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;1;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Opaque;5;True;True;0;False;Opaque;;Geometry;All;14;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;5;True;0;0;False;-1;0;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;-1;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;12;0;10;0
WireConnection;12;1;4;0
WireConnection;24;0;12;0
WireConnection;25;0;24;0
WireConnection;25;1;22;0
WireConnection;26;0;25;0
WireConnection;14;0;26;0
WireConnection;16;0;14;0
WireConnection;16;2;23;0
WireConnection;18;0;16;0
WireConnection;29;3;30;0
WireConnection;27;0;18;0
WireConnection;31;2;29;0
WireConnection;32;0;33;0
WireConnection;32;1;31;0
WireConnection;37;0;36;0
WireConnection;37;1;35;0
WireConnection;38;0;37;0
WireConnection;34;0;32;0
WireConnection;39;0;38;0
WireConnection;20;0;9;0
WireConnection;20;1;8;0
WireConnection;20;2;40;0
WireConnection;20;3;39;0
WireConnection;0;0;1;0
WireConnection;0;2;20;0
WireConnection;0;3;2;0
WireConnection;0;4;3;0
ASEEND*/
//CHKSM=89350FE89EEC97F4383C2AE0F7FBA1B72CFB9B99