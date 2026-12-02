using UnityEngine;

public class CharacterEnergyController : MonoBehaviour
{
    [SerializeField] private Renderer characterRenderer;
    [SerializeField] private Transform energyOrigin;

    private MaterialPropertyBlock propertyBlock;

    private static readonly int EnergyPositionID =
        Shader.PropertyToID("_EnergyPosition");

    private void Awake()
    {
        propertyBlock = new MaterialPropertyBlock();
    }

    private void LateUpdate()
    {
        characterRenderer.GetPropertyBlock(propertyBlock);

        propertyBlock.SetVector(
            EnergyPositionID,
            energyOrigin.position
        );

        characterRenderer.SetPropertyBlock(propertyBlock);
    }
}
