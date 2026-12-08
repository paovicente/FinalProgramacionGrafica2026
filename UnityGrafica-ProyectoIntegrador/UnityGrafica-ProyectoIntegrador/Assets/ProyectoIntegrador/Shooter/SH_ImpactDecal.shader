// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_ImpactDecal"
{
	Properties
	{
		[Header(Superficie base)]_MainTex("MainTex", 2D) = "white" {}
		_BaseColor("BaseColor", Color) = (1,1,1,0)
		_Smoothness("Smoothness", Float) = 0
		_BurnColor("BurnColor", Color) = (0.3867925,0.3521271,0.3521271,0)
		[Header(Quemadura del impacto)]_ImpactInnerRadius("ImpactInnerRadius", Float) = 0
		_ImpactOuterRadius("ImpactOuterRadius", Float) = 0
		_BurnNoiseScale("BurnNoiseScale", Range( 1 , 50)) = 0
		_BurnNoiseStrength("BurnNoiseStrength", Range( 0 , 0.5)) = 0
		_BurnSmoothness("BurnSmoothness", Range( 0 , 1)) = 0
		[Header(Fracturas)]_CrackColor("CrackColor", Color) = (0,0,0,0)
		_CrackScale("CrackScale", Float) = 0
		_CrackWidth("CrackWidth", Float) = 0
		_CrackDepth("CrackDepth", Range( 0 , 3)) = 0
		[HDR][Header(Emision energetica)]_ImpactEmissionColor("ImpactEmissionColor", Color) = (0,0,0,0)
		_ImpactHeat("ImpactHeat", Range( 0 , 10)) = 0
		[Header(Control y animacion del impacto)]_ImpactPosition("ImpactPosition", Vector) = (0,0,0,0)
		_ImpactActive("ImpactActive", Range( 0 , 1)) = 0
		_CrackGrowth("CrackGrowth", Range( 0 , 1)) = 0
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Opaque"  "Queue" = "Geometry+0" "IsEmissive" = "true"  }
		Cull Back
		ZWrite On
		ZTest LEqual
		Blend SrcAlpha OneMinusSrcAlpha
		
		CGINCLUDE
		#include "UnityPBSLighting.cginc"
		#include "Lighting.cginc"
		#pragma target 3.0
		#ifdef UNITY_PASS_SHADOWCASTER
			#undef INTERNAL_DATA
			#undef WorldReflectionVector
			#undef WorldNormalVector
			#define INTERNAL_DATA half3 internalSurfaceTtoW0; half3 internalSurfaceTtoW1; half3 internalSurfaceTtoW2;
			#define WorldReflectionVector(data,normal) reflect (data.worldRefl, half3(dot(data.internalSurfaceTtoW0,normal), dot(data.internalSurfaceTtoW1,normal), dot(data.internalSurfaceTtoW2,normal)))
			#define WorldNormalVector(data,normal) half3(dot(data.internalSurfaceTtoW0,normal), dot(data.internalSurfaceTtoW1,normal), dot(data.internalSurfaceTtoW2,normal))
		#endif
		struct Input
		{
			float3 worldPos;
			float3 worldNormal;
			INTERNAL_DATA
			float2 uv_texcoord;
		};

		uniform float _CrackWidth;
		uniform float _CrackScale;
		uniform float _ImpactInnerRadius;
		uniform float _CrackGrowth;
		uniform float _ImpactOuterRadius;
		uniform float3 _ImpactPosition;
		uniform float _BurnNoiseScale;
		uniform float _BurnNoiseStrength;
		uniform float _ImpactActive;
		uniform float _CrackDepth;
		uniform sampler2D _MainTex;
		uniform float4 _MainTex_ST;
		uniform float4 _BaseColor;
		uniform float4 _BurnColor;
		uniform float4 _CrackColor;
		uniform float4 _ImpactEmissionColor;
		uniform float _ImpactHeat;
		uniform float _Smoothness;
		uniform float _BurnSmoothness;


		float2 voronoihash35( float2 p )
		{
			
			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
			return frac( sin( p ) *43758.5453);
		}


		float voronoi35( float2 v, float time, inout float2 id, inout float2 mr, float smoothness )
		{
			float2 n = floor( v );
			float2 f = frac( v );
			float F1 = 8.0;
			float F2 = 8.0; float2 mg = 0;
			for ( int j = -1; j <= 1; j++ )
			{
				for ( int i = -1; i <= 1; i++ )
			 	{
			 		float2 g = float2( i, j );
			 		float2 o = voronoihash35( n + g );
					o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
					float d = 0.5 * dot( r, r );
			 		if( d<F1 ) {
			 			F2 = F1;
			 			F1 = d; mg = g; mr = r; id = o;
			 		} else if( d<F2 ) {
			 			F2 = d;
			 		}
			 	}
			}
			
F1 = 8.0;
for ( int j = -2; j <= 2; j++ )
{
for ( int i = -2; i <= 2; i++ )
{
float2 g = mg + float2( i, j );
float2 o = voronoihash35( n + g );
		o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
float d = dot( 0.5 * ( r + mr ), normalize( r - mr ) );
F1 = min( F1, d );
}
}
return F1;
		}


		float3 mod3D289( float3 x ) { return x - floor( x / 289.0 ) * 289.0; }

		float4 mod3D289( float4 x ) { return x - floor( x / 289.0 ) * 289.0; }

		float4 permute( float4 x ) { return mod3D289( ( x * 34.0 + 1.0 ) * x ); }

		float4 taylorInvSqrt( float4 r ) { return 1.79284291400159 - r * 0.85373472095314; }

		float snoise( float3 v )
		{
			const float2 C = float2( 1.0 / 6.0, 1.0 / 3.0 );
			float3 i = floor( v + dot( v, C.yyy ) );
			float3 x0 = v - i + dot( i, C.xxx );
			float3 g = step( x0.yzx, x0.xyz );
			float3 l = 1.0 - g;
			float3 i1 = min( g.xyz, l.zxy );
			float3 i2 = max( g.xyz, l.zxy );
			float3 x1 = x0 - i1 + C.xxx;
			float3 x2 = x0 - i2 + C.yyy;
			float3 x3 = x0 - 0.5;
			i = mod3D289( i);
			float4 p = permute( permute( permute( i.z + float4( 0.0, i1.z, i2.z, 1.0 ) ) + i.y + float4( 0.0, i1.y, i2.y, 1.0 ) ) + i.x + float4( 0.0, i1.x, i2.x, 1.0 ) );
			float4 j = p - 49.0 * floor( p / 49.0 );  // mod(p,7*7)
			float4 x_ = floor( j / 7.0 );
			float4 y_ = floor( j - 7.0 * x_ );  // mod(j,N)
			float4 x = ( x_ * 2.0 + 0.5 ) / 7.0 - 1.0;
			float4 y = ( y_ * 2.0 + 0.5 ) / 7.0 - 1.0;
			float4 h = 1.0 - abs( x ) - abs( y );
			float4 b0 = float4( x.xy, y.xy );
			float4 b1 = float4( x.zw, y.zw );
			float4 s0 = floor( b0 ) * 2.0 + 1.0;
			float4 s1 = floor( b1 ) * 2.0 + 1.0;
			float4 sh = -step( h, 0.0 );
			float4 a0 = b0.xzyw + s0.xzyw * sh.xxyy;
			float4 a1 = b1.xzyw + s1.xzyw * sh.zzww;
			float3 g0 = float3( a0.xy, h.x );
			float3 g1 = float3( a0.zw, h.y );
			float3 g2 = float3( a1.xy, h.z );
			float3 g3 = float3( a1.zw, h.w );
			float4 norm = taylorInvSqrt( float4( dot( g0, g0 ), dot( g1, g1 ), dot( g2, g2 ), dot( g3, g3 ) ) );
			g0 *= norm.x;
			g1 *= norm.y;
			g2 *= norm.z;
			g3 *= norm.w;
			float4 m = max( 0.6 - float4( dot( x0, x0 ), dot( x1, x1 ), dot( x2, x2 ), dot( x3, x3 ) ), 0.0 );
			m = m* m;
			m = m* m;
			float4 px = float4( dot( x0, g0 ), dot( x1, g1 ), dot( x2, g2 ), dot( x3, g3 ) );
			return 42.0 * dot( m, px);
		}


		float3 PerturbNormal107_g1( float3 surf_pos, float3 surf_norm, float height, float scale )
		{
			// "Bump Mapping Unparametrized Surfaces on the GPU" by Morten S. Mikkelsen
			float3 vSigmaS = ddx( surf_pos );
			float3 vSigmaT = ddy( surf_pos );
			float3 vN = surf_norm;
			float3 vR1 = cross( vSigmaT , vN );
			float3 vR2 = cross( vN , vSigmaS );
			float fDet = dot( vSigmaS , vR1 );
			float dBs = ddx( height );
			float dBt = ddy( height );
			float3 vSurfGrad = scale * 0.05 * sign( fDet ) * ( dBs * vR1 + dBt * vR2 );
			return normalize ( abs( fDet ) * vN - vSurfGrad );
		}


		void surf( Input i , inout SurfaceOutputStandard o )
		{
			float3 ase_worldPos = i.worldPos;
			float3 surf_pos107_g1 = ase_worldPos;
			float3 ase_worldNormal = WorldNormalVector( i, float3( 0, 0, 1 ) );
			float3 surf_norm107_g1 = ase_worldNormal;
			float time35 = 0.0;
			float2 coords35 = i.uv_texcoord * _CrackScale;
			float2 id35 = 0;
			float2 uv35 = 0;
			float voroi35 = voronoi35( coords35, time35, id35, uv35, 0 );
			float smoothstepResult36 = smoothstep( 0.0 , _CrackWidth , voroi35);
			float ImpactInnerRadius55 = _ImpactInnerRadius;
			float ImpactOuterRadius57 = _ImpactOuterRadius;
			float3 WorldPosition26 = ase_worldPos;
			float ImpactDistance67 = distance( WorldPosition26 , _ImpactPosition );
			float smoothstepResult64 = smoothstep( ( ImpactInnerRadius55 * _CrackGrowth ) , max( ( ImpactOuterRadius57 * _CrackGrowth ) , 0.001 ) , ImpactDistance67);
			float simplePerlin3D21 = snoise( ( WorldPosition26 * _BurnNoiseScale ) );
			simplePerlin3D21 = simplePerlin3D21*0.5 + 0.5;
			float smoothstepResult14 = smoothstep( ImpactInnerRadius55 , ImpactOuterRadius57 , ( ( simplePerlin3D21 * _BurnNoiseStrength ) + ImpactDistance67 ));
			float ImpactMask69 = ( ( 1.0 - smoothstepResult14 ) * _ImpactActive );
			float CrackGrowthMask75 = ( ( 1.0 - smoothstepResult64 ) * ImpactMask69 * _CrackGrowth );
			float temp_output_41_0 = ( ( 1.0 - smoothstepResult36 ) * CrackGrowthMask75 );
			float height107_g1 = ( 1.0 - temp_output_41_0 );
			float scale107_g1 = _CrackDepth;
			float3 localPerturbNormal107_g1 = PerturbNormal107_g1( surf_pos107_g1 , surf_norm107_g1 , height107_g1 , scale107_g1 );
			float3 ase_worldTangent = WorldNormalVector( i, float3( 1, 0, 0 ) );
			float3 ase_worldBitangent = WorldNormalVector( i, float3( 0, 1, 0 ) );
			float3x3 ase_worldToTangent = float3x3( ase_worldTangent, ase_worldBitangent, ase_worldNormal );
			float3 worldToTangentDir42_g1 = mul( ase_worldToTangent, localPerturbNormal107_g1);
			o.Normal = worldToTangentDir42_g1;
			float2 uv_MainTex = i.uv_texcoord * _MainTex_ST.xy + _MainTex_ST.zw;
			float4 lerpResult17 = lerp( ( tex2D( _MainTex, uv_MainTex ) * _BaseColor ) , _BurnColor , ImpactMask69);
			float4 lerpResult39 = lerp( lerpResult17 , _CrackColor , temp_output_41_0);
			o.Albedo = lerpResult39.rgb;
			o.Emission = ( temp_output_41_0 * _ImpactEmissionColor * _ImpactHeat ).rgb;
			float lerpResult52 = lerp( _Smoothness , _BurnSmoothness , ImpactMask69);
			o.Smoothness = lerpResult52;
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
				float2 customPack1 : TEXCOORD1;
				float4 tSpace0 : TEXCOORD2;
				float4 tSpace1 : TEXCOORD3;
				float4 tSpace2 : TEXCOORD4;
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
				Input customInputData;
				float3 worldPos = mul( unity_ObjectToWorld, v.vertex ).xyz;
				half3 worldNormal = UnityObjectToWorldNormal( v.normal );
				half3 worldTangent = UnityObjectToWorldDir( v.tangent.xyz );
				half tangentSign = v.tangent.w * unity_WorldTransformParams.w;
				half3 worldBinormal = cross( worldNormal, worldTangent ) * tangentSign;
				o.tSpace0 = float4( worldTangent.x, worldBinormal.x, worldNormal.x, worldPos.x );
				o.tSpace1 = float4( worldTangent.y, worldBinormal.y, worldNormal.y, worldPos.y );
				o.tSpace2 = float4( worldTangent.z, worldBinormal.z, worldNormal.z, worldPos.z );
				o.customPack1.xy = customInputData.uv_texcoord;
				o.customPack1.xy = v.texcoord;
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
				surfIN.uv_texcoord = IN.customPack1.xy;
				float3 worldPos = float3( IN.tSpace0.w, IN.tSpace1.w, IN.tSpace2.w );
				half3 worldViewDir = normalize( UnityWorldSpaceViewDir( worldPos ) );
				surfIN.worldPos = worldPos;
				surfIN.worldNormal = float3( IN.tSpace0.z, IN.tSpace1.z, IN.tSpace2.z );
				surfIN.internalSurfaceTtoW0 = IN.tSpace0.xyz;
				surfIN.internalSurfaceTtoW1 = IN.tSpace1.xyz;
				surfIN.internalSurfaceTtoW2 = IN.tSpace2.xyz;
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
442;73;975;473;1643.161;102.962;4.041249;False;False
Node;AmplifyShaderEditor.CommentaryNode;29;-1771.52,31.10229;Inherit;False;465.0128;237.473;world pos;2;12;26;;1,1,1,1;0;0
Node;AmplifyShaderEditor.WorldPosInputsNode;12;-1721.52,85.57531;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.RegisterLocalVarNode;26;-1530.507,81.10235;Inherit;False;WorldPosition;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.CommentaryNode;18;-1789.296,695.4443;Inherit;False;1675.315;482.6765;máscara de impacto por distancia + deformacion de la quemadura del rayo en la pared;17;16;15;10;14;25;13;23;20;21;7;27;24;19;28;56;58;67;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;28;-1690.408,735.8608;Inherit;False;26;WorldPosition;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;19;-1759.862,815.5899;Inherit;False;Property;_BurnNoiseScale;BurnNoiseScale;6;0;Create;True;0;0;0;False;0;False;0;8;1;50;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;27;-1570.319,938.0406;Inherit;False;26;WorldPosition;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.Vector3Node;7;-1565.896,1015.681;Inherit;False;Property;_ImpactPosition;ImpactPosition;15;0;Create;True;0;0;0;False;2;Header(Control y animacion del impacto);;False;0,0,0;2.86,1.46,6.21;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;24;-1457.676,736.4828;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;9;-1760.237,471.443;Inherit;False;Property;_ImpactOuterRadius;ImpactOuterRadius;5;0;Create;True;0;0;0;False;0;False;0;0.8;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.DistanceOpNode;13;-1325.591,991.6552;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;20;-1371.381,844.688;Inherit;False;Property;_BurnNoiseStrength;BurnNoiseStrength;7;0;Create;True;0;0;0;False;0;False;0;0.15;0;0.5;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;8;-1753.368,375.2337;Inherit;False;Property;_ImpactInnerRadius;ImpactInnerRadius;4;0;Create;True;0;0;0;False;3;Header(Quemadura del impacto);;;False;0;0.3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;21;-1319.504,733.6862;Inherit;False;Simplex3D;True;False;2;0;FLOAT3;0,0,0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;55;-1551.152,374.0749;Inherit;False;ImpactInnerRadius;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;57;-1550.196,477.1552;Inherit;False;ImpactOuterRadius;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;67;-1158.807,999.6431;Inherit;False;ImpactDistance;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;23;-988.7167,826.2874;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;25;-837.6086,864.0698;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;56;-881.6759,975.9813;Inherit;False;55;ImpactInnerRadius;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;76;-1822.047,1293.203;Inherit;False;1458.206;490.4022;crecimiento progresivo de la marca en la pared;14;65;62;59;60;54;63;64;66;72;74;73;61;68;75;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;58;-861.6863,1071.488;Inherit;False;57;ImpactOuterRadius;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;54;-1772.047,1475.438;Inherit;False;Property;_CrackGrowth;CrackGrowth;17;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;14;-632.4059,893.728;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;61;-1718.558,1603.884;Inherit;False;57;ImpactOuterRadius;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;60;-1761.351,1353.153;Inherit;False;55;ImpactInnerRadius;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;62;-1417.841,1613.047;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;15;-473.0258,801.4441;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;10;-605.6605,1016.208;Inherit;False;Property;_ImpactActive;ImpactActive;16;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;59;-1405.529,1444.279;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMaxOpNode;63;-1297.325,1615.315;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.001;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;16;-318.3514,853.1594;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;68;-1436.759,1343.203;Inherit;False;67;ImpactDistance;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.WireNode;74;-1449.469,1701.605;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;40;18.39807,306.9315;Inherit;False;972.8868;471.9725;grietas;10;78;39;32;41;37;36;35;31;30;33;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SmoothstepOpNode;64;-1153.011,1497.22;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;69;-176.9603,859.1096;Inherit;False;ImpactMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;30;24.37315,676.6072;Inherit;False;Property;_CrackScale;CrackScale;10;0;Create;True;0;0;0;False;0;False;0;60;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.WireNode;73;-807.4683,1688.605;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;33;25.89911,522.5887;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.OneMinusNode;65;-950.8693,1499.515;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;72;-975.4684,1569.605;Inherit;False;69;ImpactMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;66;-766.8655,1503.2;Inherit;False;3;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;31;237.2286,679.4499;Inherit;False;Property;_CrackWidth;CrackWidth;11;0;Create;True;0;0;0;False;0;False;0;0.04;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;35;251.6906,530.3673;Inherit;False;0;0;1;4;1;False;1;False;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.RegisterLocalVarNode;75;-604.8406,1537.192;Inherit;False;CrackGrowthMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;5;-781.3336,17.8736;Inherit;True;Property;_MainTex;MainTex;0;0;Create;True;0;0;0;False;1;Header(Superficie base);False;-1;None;a9f953c7353804247b8c3ed6e1c46a2e;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;2;-722.4996,247.4428;Inherit;False;Property;_BaseColor;BaseColor;1;0;Create;True;0;0;0;False;0;False;1,1,1,0;1,1,1,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SmoothstepOpNode;36;442.0056,581.584;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;11;-435.4946,284.9205;Inherit;False;Property;_BurnColor;BurnColor;3;0;Create;True;0;0;0;False;0;False;0.3867925,0.3521271,0.3521271,0;0.3333331,0.3333331,0.3333331,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.WireNode;71;-33.44067,741.1503;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;6;-426.4946,80.14631;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;78;550.786,698.863;Inherit;False;75;CrackGrowthMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;37;612.9283,596.8583;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;17;-118.9819,331.293;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ColorNode;32;458.2256,400.2919;Inherit;False;Property;_CrackColor;CrackColor;9;0;Create;True;0;0;0;False;2;Header(Fracturas);;False;0,0,0,0;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;41;763.5245,634.9182;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;39;850.8098,362.0179;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.WireNode;49;1120.094,260.6773;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;47;1007.497,866.0992;Inherit;False;Property;_ImpactHeat;ImpactHeat;14;0;Create;True;0;0;0;False;0;False;0;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;70;1113.991,1137.035;Inherit;False;69;ImpactMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;4;1077.809,957.552;Inherit;False;Property;_Smoothness;Smoothness;2;0;Create;True;0;0;0;False;0;False;0;0.4;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;51;965.0724,1052.517;Inherit;False;Property;_BurnSmoothness;BurnSmoothness;8;0;Create;True;0;0;0;False;0;False;0;0.15;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;43;1054.939,476.9649;Inherit;False;Property;_CrackDepth;CrackDepth;12;0;Create;True;0;0;0;False;0;False;0;0.5;0;3;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;46;1053.07,682.7349;Inherit;False;Property;_ImpactEmissionColor;ImpactEmissionColor;13;2;[HDR];[Header];Create;True;1;Emision energetica;0;0;False;0;False;0,0,0,0;0,0.7490196,1,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.OneMinusNode;44;1101.18,376.1667;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;52;1410.86,918.2468;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.FunctionNode;45;1324.521,377.9126;Inherit;False;Normal From Height;-1;;1;1942fe2c5f1a1f94881a33d532e4afeb;0;2;20;FLOAT;0;False;110;FLOAT;1;False;2;FLOAT3;40;FLOAT3;0
Node;AmplifyShaderEditor.WireNode;50;1596.327,266.9984;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;48;1389.3,594.687;Inherit;False;3;3;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;1;1694.071,506.2322;Float;False;True;-1;2;ASEMaterialInspector;0;0;Standard;SH_ImpactDecal;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;1;False;-1;3;False;-1;False;0;False;-1;0;False;-1;False;0;Opaque;0.5;True;True;0;False;Opaque;;Geometry;All;14;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;True;2;5;False;-1;10;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;-1;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;26;0;12;0
WireConnection;24;0;28;0
WireConnection;24;1;19;0
WireConnection;13;0;27;0
WireConnection;13;1;7;0
WireConnection;21;0;24;0
WireConnection;55;0;8;0
WireConnection;57;0;9;0
WireConnection;67;0;13;0
WireConnection;23;0;21;0
WireConnection;23;1;20;0
WireConnection;25;0;23;0
WireConnection;25;1;67;0
WireConnection;14;0;25;0
WireConnection;14;1;56;0
WireConnection;14;2;58;0
WireConnection;62;0;61;0
WireConnection;62;1;54;0
WireConnection;15;0;14;0
WireConnection;59;0;60;0
WireConnection;59;1;54;0
WireConnection;63;0;62;0
WireConnection;16;0;15;0
WireConnection;16;1;10;0
WireConnection;74;0;54;0
WireConnection;64;0;68;0
WireConnection;64;1;59;0
WireConnection;64;2;63;0
WireConnection;69;0;16;0
WireConnection;73;0;74;0
WireConnection;65;0;64;0
WireConnection;66;0;65;0
WireConnection;66;1;72;0
WireConnection;66;2;73;0
WireConnection;35;0;33;0
WireConnection;35;2;30;0
WireConnection;75;0;66;0
WireConnection;36;0;35;0
WireConnection;36;2;31;0
WireConnection;71;0;69;0
WireConnection;6;0;5;0
WireConnection;6;1;2;0
WireConnection;37;0;36;0
WireConnection;17;0;6;0
WireConnection;17;1;11;0
WireConnection;17;2;71;0
WireConnection;41;0;37;0
WireConnection;41;1;78;0
WireConnection;39;0;17;0
WireConnection;39;1;32;0
WireConnection;39;2;41;0
WireConnection;49;0;39;0
WireConnection;44;0;41;0
WireConnection;52;0;4;0
WireConnection;52;1;51;0
WireConnection;52;2;70;0
WireConnection;45;20;44;0
WireConnection;45;110;43;0
WireConnection;50;0;49;0
WireConnection;48;0;41;0
WireConnection;48;1;46;0
WireConnection;48;2;47;0
WireConnection;1;0;50;0
WireConnection;1;1;45;40
WireConnection;1;2;48;0
WireConnection;1;4;52;0
ASEEND*/
//CHKSM=CEBAEB1C3C9E80AA819FE52A1ECCBEA7CB1E2794