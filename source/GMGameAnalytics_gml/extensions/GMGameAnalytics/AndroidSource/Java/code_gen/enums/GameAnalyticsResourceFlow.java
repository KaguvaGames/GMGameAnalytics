// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsResourceFlow
{
    Source((int)1),
    Sink((int)2);

    private final int value;
    private GameAnalyticsResourceFlow(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsResourceFlow from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsResourceFlow.Source;
            case 2:
                return GameAnalyticsResourceFlow.Sink;
            default:
                return null;
        }
    }
}